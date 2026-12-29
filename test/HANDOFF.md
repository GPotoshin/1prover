> **Historical handoff.** The current audit is [STATUS.md](STATUS.md).
> The original 20,000 ms dump omitted duplicate names and five runs exceeded
> their deadline. Keep that dump as historical evidence. The revised
> [verdicts.py](verdicts.py) checks complete JSON rows and rejects incomplete
> dumps. Run `python3 test/verdicts.py --write --dump /tmp/odin-results.json`
> to refresh the audit. `--from /tmp/odin-results.json` rechecks documentation
> without invoking the prover. The architecture decisions are in
> [ARCHITECTURE.md](../ARCHITECTURE.md).

# The verdict sweep: what is done, what is left, and what it found

Written 2026-12-28, when the sweep was handed over. `./odin-prover` is the build of 28 December 09:44, the
machine is an 8-core M1, and the shell is zsh (no `timeout`, `sed -i ''`).

> **Status, 28 December 14:10 — done.** The gate passes on the build of 13:54: `python3 test/verdicts.py --from /tmp/verify3.json` reports *235 units, 1822 declarations, 1842 rows, 0 audit errors* and exits 0. The numbers, the refusal breakdown and the negative control are in [STATUS.md](STATUS.md) and in the README. Two of the findings below changed with that build: the runs that never ended now end, and `-timeout` now writes a JSON report (`interrupted: true`) instead of nothing. The sections under "Observations" are the record of what the 09:44 build did, and are marked where the new one differs.


The job: **every proposition in `test/` must end proved or refused, and every refusal must have its reason on
record.** `python3 test/verdicts.py` is the definition of done — it exits 0 only when nothing is left open
without an explanation.

## What is in place

- **`test/verdicts.py`** — rewritten by Astra after the handoff: it adds `--negative` (the false contracts in
  three modes), `--workers` and `--binary`, and an audit that fails on a refusal with no diagnostic, a refusal
  not named in `FRICTIONS.md`, a lost or proved `_wrong` claim, a cached answer, or a smaller inventory.
  `python3 test/verdicts.py --help` is the current interface. The rest of this bullet describes the original:
  one unit at a time, `-all -no-cache -jobs:1 -budget:B -timeout:T -json`, parses the
  verdicts and the reasons (which are on stderr, not in the JSON), and checks each open proposition's name
  against its folder's `FRICTIONS.md`.
  - `python3 test/verdicts.py` — sweep and report, exit 0/1.
  - `--write` — also write `test/STATUS.md`.
  - `--dump FILE` — keep the raw results; `--from FILE` rebuilds `STATUS.md` from them without running anything.
  - `--only PREFIX,...`, `-j`, `-b`, `-t`.
- **`test/STATUS.md`** — generated: the verdict vocabulary, a table of all 235 units, every open proposition
  with the prover's own words, and the list of runs that do not end on their own.
- **`make verdicts`** — `python3 test/verdicts.py --write $(VERDICTS_ARGS)`, `VERDICTS_ARGS` is `-j 4`.
- **`test/wrong/FRICTIONS.md`** — why every proposition in the negative control is `wrong` on purpose, and what
  `make wrong` actually checks (`_wrong  *proved` must not appear).
- **`test/toccata/{resizable_array,ropes,verifythis_PrefixSumRec}/FRICTIONS.md`** — a dated section each, with
  the `-try` witnesses for every `wrong` verdict and what would make the clause true.
- **`test/toccata/GALLERY_STATUS.md`** — points at `test/STATUS.md` now.
- **/tmp/append_frictions.py** — the appender: for every folder that has an open proposition its
  `FRICTIONS.md` does not name, append (or replace, between the `<!-- what the prover says … -->` marker and
  the end of the file) a section listing **all** the folder's open propositions with the prover's reason. It
  creates the file with a `# What was in the way` header when there is none.

## State at handover (superseded — kept as the record)

The final sweep was running in a background process:

```
python3 test/verdicts.py --write --dump /tmp/verdicts2.json -j 4 -b 20000 -t 150 | tee /tmp/verdicts2.log
```

- `/tmp/verdicts2.log` grows one line per unit (`wc -l` out of 235); `/tmp/verdicts2.json` is written when it
  ends, and `test/STATUS.md` with it. **It prints in unit order, so a slow early unit holds the log at one
  line for a while — check `ps -axo pid,etime,command | grep 'odin-prover test'` before believing it is stuck.**
- `/tmp/append_frictions.py` reads `/tmp/verdicts.json` (the 5 s-budget run) and must be pointed at
  `/tmp/verdicts2.json` (20 s budget) before it is used.
- `/tmp/sweep.json` is the first sweep (100 s wall clock per unit, `-budget:5000`): 230 units, 1222 proved,
  271 not proved, 153 wrong, 19 not verified, 15 trusted, 9 found, 2 supposed. `/tmp/triage.py` and
  `/tmp/doccheck.py` are the little scripts that summarised it.

Nothing is committed. The tree also has unrelated pre-existing changes (`fafnir.dSYM` deletions, `Makefile`,
`definitions.odin`, `explain.odin`), and `Makefile` now has the `verdicts` target.

## What is left, in order

1. **Wait for the sweep.** Read the log tail; it ends with a summary line and the list of units whose open
   proposition is not in their `FRICTIONS.md`. Then `ls -l /tmp/verdicts2.json`.
2. **Append the reasons.** Change the path in `/tmp/append_frictions.py` to `/tmp/verdicts2.json`, run it
   (`--dry` first), then read two or three of the files it wrote to check the tone matches the rest of the
   file. It prints how many folders it touched: expect about 30.
3. **Give the five new files a paragraph.** `test/toccata/{find,sf,vacid_0_binary_heaps,warshall_algorithm,wrap_lines}/FRICTIONS.md`
   do not exist yet, so the appender creates them with a generic first line. Replace that line with what the
   folder is (Hoare's FIND, the Software Foundations programs, the VACID binary heap, Warshall's transitive
   closure, the line wrapper) and what the reason means.
4. **Rebuild `test/STATUS.md`** with `python3 test/verdicts.py --from /tmp/verdicts2.json --write`, then read
   the top of it: the counts, the table, and the "Runs that do not end on their own" section.
5. **Make the gate pass:** `python3 test/verdicts.py --from /tmp/verdicts2.json` must exit 0. If a folder is
   still listed, its proposition is genuinely undocumented — add the reason by hand, do not lower the bar.
6. **Fold the numbers into `playground/ODIN_PROVER_EVALUATION.md`** (a short appendix, "the suite's own verdict
   sheet", pointing at `test/STATUS.md`) and say what changed since the report was written.
7. Commit only if the user asks.

## Debugging notes

[DEBUGGER.md](DEBUGGER.md) has the lldb recipe, the debug-build command, and the five findings from
debugging the suite on this machine: the timeout path writes its JSON (with the line-level stacks), a unit is
a tree of 5–18 processes at `-jobs:1`, the heat is inside Z3's congruence closure, wall time is refusals ×
budget, and the budget is CPU time while `-timeout` is wall time — which is why the same flags proved 1227,
1262 and 1273 on the same box.

## Observations — the findings worth keeping

### 1. Twenty units never ended in the 09:44 build — the 13:54 build fixed it

*Fixed:* with the build of 13:54, `euler001` exits in 15 s and `leftist_heap` in 4 s, the whole suite finishes with no unit killed from outside, and the slowest unit takes 86 s.

`euler001`, `just_join`, `leftist_heap`, `mergesort_array`, `mergesort_list`, `pancake_sorting`, `patience`,
`power`, `proper_cuts`, `random_access_list`, `residual`, `snapshotable_trees`, `space_saving`, `string_search`,
`there_and_back_again`, `vacid_0_red_black_trees`, `verifythis_2021_lexicographic_permutations_1`,
`verifythis_2021_shearsort_modified`, `verifythis_2024_challenge0` (all under `test/toccata/`), and the whole
`test/` tree taken as one unit, which recurses into `toccata`.

The pattern: the file's report is printed after a few seconds — every verdict, every reason, the timing table —
and then the process sits in `poll()` with **one thread and no CPU**, in `main::wait_for`. `sample` shows
nothing else alive. It never exits, so a caller that waits for the process gets nothing.

- `euler001` reports in 5.05 s and is still there after 280 s.
- `-no-ideas` does **not** bound it (still running after 280 s), so what hangs is not the invariant search.
- `-budget` does not bound it either: the propositions reach `STOPPED: proof search reached the 5000 ms work
  budget` and then the process waits anyway.
- `-timeout:N` does work: exit code **124** at N seconds, with the whole report on stderr and the line
  `-timeout: 1 proved, and this isn't finished: by_loop, solve`.
- **`-json` wrote nothing at all when `-timeout` fired** (the file was empty), so anything that drives
  odin-prover through `-json` — an editor, CI, a script — saw a stop as no output rather than as a refusal.
  *Fixed in the 13:54 build:* a stopped run writes a report with `interrupted: true`, its rows and its messages.
- Processes from earlier sessions were still alive after 14 hours, in state `UE`, and `kill -9` did not reap
  them. The prover spawns children with its own argv (several `odin-prover test/toccata/x …` at once), so
  `pkill -f 'odin-prover test'` is needed to clean up after an interrupted sweep.

### 2. `wrong` is a verdict about the clause, not about the prover — and `-try` proves it in seconds

Three units have clauses the prover refutes, and `-try` prints a concrete input for each:

| unit | proposition | witness | what it means |
|---|---|---|---|
| `resizable_array` | `get`, `set`, `append_to` | `r = &{dummy = 0, length = 1, data = []}` | `length` out of step with `len(data)`: the representation invariant `tail_is_dummy` cannot be required, because a clause cannot mention a struct with a slice in it |
| `ropes` | `get`, `concat`, `sub`, `insert_leaves` | `count = -1`, `count = maxint`, leaf `ofs + count` past `text` | every witness breaks `incount`, the invariant of the original, which is written as a `pred` and in no `requires` |
| `verifythis_PrefixSumRec` | `upsweep`, `compute_sums` | `a = [maxint, maxint, maxint, maxint]` | overflow: `sum_range` sums left to right and the code adds two halves, so they disagree exactly when the sum leaves `int` |
| `verifythis_PrefixSumRec` | `downsweep` | `a0 = [0], a = [-1, 0, 0, 0, 0, 1], left = 0, right = 1` | no overflow at all: the missing hypothesis is the child's value from `phase1`, which the file itself says it cannot state |

So all nine are the port's, not the prover's, and each is documented in its folder with the witness and the
change that would make it true (`requires incount(r)`, `requires r.length <= len(r.data)`, a no-overflow
`requires`, the `phase1` hypothesis).

### 3. A folder's own notes can be out of date

`test/toccata/base64/FRICTIONS.md` says "8 proved in 3 s". At this build, `decode` and `decode_encode` are
**not proved**, and `decode` alone takes 53 s of work. `test/toccata/binary_heaps` was listed as having open
propositions in the first sweep and has none now. Porting notes record what the session saw, not what the tree
does — which is the reason `test/STATUS.md` is generated instead of written.

### 4. `-budget` is not a per-proposition limit, and a `STOPPED` by budget is not a verdict

`base64` reports `not proved` for `decode` after **53.25 s of work** with `-budget:20000`, so the budget bounds
one search and a proposition may run several. Two very different answers then look the same in the table:

- `STOPPED in find: proof search reached the 5000 ms work budget` — out of time, no information about whether
  the proposition holds;
- `without a proof so far: an iteration makes nothing smaller` or `'invariant …' isn't kept by an iteration` —
  a real obstruction the prover can name.

The second is a refusal; the first is an unknown. `STATUS.md` keeps the message so the two stay apart, and the
first sweep at `-budget:5000` under-reports the prover next to the 60 s default.

### 5. Some `not proved` came with no reason at all

*Fixed in the 13:54 build:* every refusal now carries a diagnostic (`messages` in the JSON, attributed to the
proposition), which is why the audit can require one. An older handoff binary still produced three refusals
with no diagnostic — `mergesort_list::mergesort_ocaml`, `ropes::insert`, `test/wrong::own_delete_wrong` — so
the check is worth keeping.

`test/toccata/find`, `sf`, `warshall_algorithm` and `wrap_lines` report `not proved` with nothing after the
name in the first sweep's capture; the reason is there at the default budget in some cases
(`find`: "an iteration makes nothing smaller") and not in others. The `-all` table has no reason column, so a
finished proposition always costs a second look at stderr, and the JSON has only `notes` (the "if" condition a
proof was made under), never the obstruction.

### 6. Small things that cost time

- `-json` and the human output disagree about what exists: `found` and `supposed` (9 and 2 propositions) appear
  only as verdicts, and `trusted` carries its condition in `notes`.
- The unit is whatever the prover is pointed at, and pointing it at `test/` recurses into `toccata`: the "root
  unit" is 6 files, not a package.
- `test/test.odin` has one proposition (`max`) that is not proved, so even the loose files need a reason in
  `test/FRICTIONS.md`.
- `-try` exits 1 when it finds something, which is the opposite of the proof mode's convention (where exit 1
  means "not proved"). A script that checks both cannot reuse one exit-code rule.

## If something has to be shown to someone

`test/STATUS.md` is the answer to "is every proposition proved or refused": the table is per unit, and the
section "The open propositions, one by one" is the whole answer with the prover's words. The three `warning`
signs to look for are `**not in FRICTIONS.md**`, a row in "Runs that do not end on their own", and a `wrong`
verdict outside `test/wrong`.
