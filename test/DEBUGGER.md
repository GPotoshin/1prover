# Debugging the test suite with lldb

Written 2026-12-28 by the session that handed `test/` over to Astra. The release binary was
`0c81e85636567795`, built 13:54 from the tree at that moment; the debug build below is the same sources at 18:17.
Every stack in this file was printed by lldb on this machine, not read off the source.

## Build one you can debug

```sh
odin build . -debug -extra-linker-flags:"-lc++" -out:/tmp/odin-prover-debug     # 4 s, 34 MB
```

Do not overwrite `./odin-prover`: other sessions run sweeps against it. With `-debug`, lldb prints
`main::note_time_up at jobs.odin:78:13` instead of a bare address, which is the whole point.
The debug build is slower in wall-clock terms; the code paths are the same.

## Recipes that work here

| what | how |
|---|---|
| a breakpoint on a function | `br s -r '^main::write_report'` — **exact names do not resolve**: `br s -n main::write_report` says "pending, no locations", because the symbol is local and the resolver wants the mangled form. The regex form works. |
| a breakpoint on a line | `br s -f jobs.odin -l 78` |
| follow the run in a script | `lldb --batch -s script.lldb /tmp/odin-prover-debug`, with `run …`, then `bt 8` / `c` pairs |
| where is it now | `lldb -p PID --batch -o "thread backtrace" -o "detach"` |
| which pid | `ps -axo pid,ppid,etime,command | grep 'odin-prover'` |

Two traps:

- **`ps` `%CPU` is a lifetime average**, so a process that is parked now but computed earlier ranks highest.
  Filter on state (`ps -axo pid,stat` and `R`) or attach to the oldest live process instead.
- **A leaf may be gone before lldb attaches.** Leaves are short-lived Z3 helpers. Attach to the oldest
  process of the tree, or retry; `attach failed` means the pid vanished, not that the tool is stuck.

## Finding 1 — the timeout path is intact: `-timeout` does write the JSON report

The report Astra lost on `test/advent -timeout:150` is not lost any more. With `-timeout:8 -json`, lldb stops
three times, in this order:

```
main::note_time_up at jobs.odin:78:13            <- run_theorem_jobs at jobs.odin:162:3  <- main at main.odin:126:2
main::end_after_interrupt at jobs.odin:92:31     <- main at main.odin:127:23
main::write_report at report.odin:182:24         <- finish_run at main.odin:150:21
                                                 <- end_after_interrupt at jobs.odin:100:2
                                                 <- main at main.odin:127:23
Process exited with status = 124 (0x0000007c)
```

`end_after_interrupt` (jobs.odin:92) finalises the packages, the log entries and the run, and `finish_run`
calls `write_report` **inside** that path (main.odin:150), before the `-timeout` status is returned. So the
JSON is complete on a deadline, and the exit code carries the verdict. Measured:

```
./odin-prover test/advent -all -no-cache -jobs:1 -budget:5000 -timeout:30 -json > /tmp/adv30.json
exit 124 · 17 389 bytes · valid JSON · "interrupted": true · 54 theorems · 17 messages
./odin-prover test/advent -all -no-cache -jobs:1 -budget:5000 -timeout:60 -json
exit 1   · 12 142 bytes · valid JSON · "interrupted": false · 54 theorems · 3 messages
```

Two consequences for the audit: a stopped run can be recorded with `interrupted: true` and its rows used, and
the older binaries (the ones Astra froze in `/tmp`) are what produced the empty file. Pin every measurement to
a binary hash; this tree was rebuilt three times in one afternoon.

## Finding 2 — one unit is a tree of 5 to 18 processes, even with `-jobs:1`

`ps` during `test/toccata/verifythis_2018_register_allocation` with `-jobs:1` showed this, ten times over:

```
49459  main          -> 49460 -> 49463
                            \-> 49597
                         49556 -> 49557
                            \-> 49638
```

and the process count swung between 5 and 18 inside one unit. Four units in parallel therefore put 20 to 70
`odin-prover` processes on 8 cores — the "load ~70" Astra measured is the design, not a leak.

Where each level sits:

```
top-level:    poll <- main::wait_for (processes_unix.odin:98) <- run_theorem_jobs (jobs.odin:181) <- main (main.odin:126)
per theorem:  read <- main::prove_theorem <- run_theorem_jobs (a child that runs jobs of its own)
parked ones:  poll <- main::begin_to_pause (processes_unix.odin:225) <- _sigtramp
```

A parked child is in one of three places, and they mean different things:

- **`wait_for` with pipes** — the process is waiting for its own children (processes_unix.odin:98, called from
  jobs.odin:181). That is the normal state of a parent.
- **`wait_for` with no pipes** — it is waiting for a token in `take_token` (jobs.odin:120): one of `-jobs`
  tokens, plus a single `helper_tokens` slot that only the small-world searches may take
  (`make_tokens(&helper_tokens, 1)`, jobs.odin:113). Anything that needs a helper token is serialised to one
  at a time per run, whatever `-jobs` says.
- **`begin_to_pause` (processes_unix.odin:213–228)** — not a token at all: the child was preempted by its own
  `SIGPROF` timer, wrote `PAUSED` to its parent, and is polling its control pipe for the byte that says how
  many milliseconds it may continue with. It sits inside the signal handler while Z3 is, by design, unaware.

Two things follow: the tree is deeper than the number of propositions, so **`-jobs` is not a cap on
processes**; and a stack in `begin_to_pause` is the pause handshake, not a lock.

## Finding 3 — when a process does compute, it is inside Z3

Sampling the busiest live process of `test/toccata/power` and `test/advent` gave these top frames, repeated:

```
chashtable <- chashtable <- smt::cg_table::erase <- smt::context::remove_parents_from_cg_table
chashtable <- chashtable <- chashtable <- ast_manager::register_node_core
ast_manager::coercion_needed <- ast_manager::coercion_needed <- ast_manager::mk_app_core <- ast_manager::mk_app
basic_interval_manager, malloc_size, getrusage      (the prover's own frames, rare)
```

So the cost is congruence-closure bookkeeping and AST construction inside Z3 — the same large fact set being
hashed, inserted and erased — not the prover's own loops. The lever is therefore how much is handed to Z3
(facts, axioms, unfolded predicates), not the iteration code in `attempts.odin`.

## Finding 4 — the wall time of a unit is the sum of its refusals, times the budget

`-times` lines up with the refusal list: proved obligations are 10–120 ms, and the units that take a minute
are the ones whose obligations run out the budget.

```
test/toccata/power                              35.73 s  5 not proved   (of_sum 6.82, of_square 8.78, fast_exp 7.00, fast_exp_with 8.07)
test/toccata/verifythis_2018_register_allocation 54.29 s  4 proved, 2 not proved   (rem 13.00 s, irc 41.03 s)
```

`-jobs` buys about 3× where the obligations are independent, and nothing where they are not:

| unit | `-jobs:1` | `-jobs:4` |
|---|---|---|
| `test/advent` | 31.8 s | **10.3 s** |
| `test/toccata/multiprecision` | 43.3 s | **14.9 s** |
| `test/toccata/power` | 35.0 s | 38.4 s |

`power` is the exception because its five obligations are lemmas of one another — they cannot overlap. That is
the shape to look for when a folder stays slow at `-jobs:4`.

For the verdict sweep this matters directly: `test/verdicts.py --workers 1` is why a 235-unit pass takes ten
minutes. `--workers 4` cuts the multi-refusal folders by ~3×. The price is variance: the same flags proved
1227, 1262 and 1273 propositions on this box depending on load, so a sweep that decides pass/fail on counts
must run on an idle machine, and `STATUS.md` should say which build and which load it was taken under.

## Finding 5 — the budget counts CPU time, the timeout counts wall time

This is the answer to "the same flags proved 1227, 1262 and 1273 on this box".

- The budget and the Z3 timeout run on **CPU time**: `time_of_processor` uses `PROCESS_CPUTIME_ID`
  (processes_unix.odin:168), `limit_seconds` sets `RLIMIT_CPU`, and `start_timer` arms `ITIMER_VIRTUAL` with
  `SIGVTALRM` to interrupt Z3 and, on the second tick, `end_now()` (processes_unix.odin:189–199). The comment
  there states the intent: "only the time of the processor counts, so that everything that is proved is also
  proved while the computer is busy".
- The deadline does not: `note_time_up` compares `time.tick_since(began_at)` against `-timeout` (jobs.odin:75),
  which is wall clock. So a loaded machine loses propositions only where `-timeout` cuts the unit, and those
  rows come back as `proof phase reached -timeout:N`, not as budget stops.

For a reproducible count: either run on an idle box, or drop `-timeout` from the verdict run (it is only a
safety net now that no unit hangs) and keep `-budget`. The variance Astra saw came from the wall-clock cap,
not from Z3.

## What is worth a debugger next

1. **`end_now(1)` in `take_token` (jobs.odin:124)** — "is_orphan(verifier.parent)" ends a process with status 1
   and no report. If a parent dies (a killed sweep, a closed pipe), a child can take results with it. Watch it
   with `br s -f jobs.odin -l 124`.
2. **The single helper token (jobs.odin:113)** — every small-world search in a run goes through one slot. If a
   folder is all refusals and stalls at `-jobs:4`, this is the first thing to check, with a breakpoint on
   `take_token` counting which pool answered.
3. **`is_out_of_time` (processes_unix.odin:192) calling `end_now()`** — a child that decides it is out of time
   exits without a report; the parent then records what it has. Worth confirming that this never fires for the
   parent, which would explain a silent short report.
4. **`-budget` accounting** — the budget is per search, and a proposition runs several (`base64::decode` used
   53 s of work under a 20 s budget). A breakpoint on the place the budget is checked tells whether that is
   intended, and it is the number Astra needs to quote with any "not proved".
