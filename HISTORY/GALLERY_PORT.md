# Porting the whole Why3 gallery: what it took, and what odin-prover still cannot do

This is the record of porting the Toccata Why3 gallery (<https://toccata.gitlabpages.inria.fr/toccata/gallery/why3.en.html>,
218 entries) into `test/toccata/`, one folder per example. It is written for whoever repeats this: the sources, the
mistakes, the frictions that were odin-prover's fault, and the ones that were ours.

Written 27 December 2026, after the port of the 124 entries that were still missing.

## 1. Where the code comes from (and the three traps)

The gallery site itself stopped answering: `toccata.gitlabpages.inria.fr` times out on both schemes. What works is a
**GitHub mirror of the Why3 repository**, and it is a better source than the gallery page ever was, because it is the
original `.mlw` and not a rendered page:

```text
https://raw.githubusercontent.com/AdaCore/why3/master/examples/<name>.mlw
```

Examples that are several files live in `examples/<name>/` (the gallery says "This example is split into several files");
`vacid_0_binary_heaps` is four files, `WP_revisited` is two, and `tools.port_helper` concatenates them with a
`(* ---- path ---- *)` header per file. The tree listing is one request:

```text
https://api.github.com/repos/AdaCore/why3/git/trees/master?recursive=1     # 6268 entries, 427 .mlw under examples/
```

`sh test/toccata/port_helper.sh <name>` implements this; `--all` does every name in `GALLERY_BATCHES.md`. All 123 of the
124 sources are cached in `/tmp/gal/<name>.mlw`, so a port needs no network at all.

Three traps, in the order they cost time:

1. **http is refused, https is not.** The first helper fetched `http://web.archive.org/...`. Port 80 is refused outright
   (`curl: (7) Failed to connect to web.archive.org port 80`), so every download looked like a dead site while https was
   fine. Worse, the failure was cached: a `302` body or a navigation-only capture was written to `/tmp/gal/<name>.html`
   and every later attempt reused it, which made an intermittent problem look permanent.
2. **Wayback rate-limits by address.** Eight sessions fetching at once is what gets blocked, and then the block lasts
   minutes. Retrying in a loop makes it longer. The fix is organisational, not technical: fetch **once**, by one person,
   into `/tmp/gal`, and have everyone read from there. `--all` exists for exactly that.
3. **Some captures have no code.** `sumrange`, `vacid_0_binary_heaps` and `hoare_logic_and_games` have wayback captures
   whose `<pre>` blocks are missing or are navigation only. The mirror has the first two. `hoare_logic_and_games` is the
   one name that exists **nowhere**: not in the mirror on any tag from 1.5.1 to 1.8.0, not in `examples_in_progress/`,
   and its page is a stub whose ZIP of the development was never archived. It stays unported.

## 2. The one rule that costs an hour if you learn it twice

A loop invariant goes **directly above the `for`**, never inside the body and never after the first statement:

```odin
/* @Verif
invariant 0 <= i && i <= len(a)
*/
for i < len(a) { ... }
```

Put it one line lower and odin-prover says `there is no loop right below, so only assert, use, label and ghost can be here`.
The message is clear once you know it, and it is the single most common mistake in a fresh port: it cost two rounds on
`bubble_sort` and one on `insertion_sort` before it went into `GALLERY_STATUS.md`.

Everything else about a port is mechanical: `requires`/`ensures` above the `proc`, one `@Verif` block can carry several
clauses, and a folder is `<name>.odin` (the port plus its clauses, no `main`) plus `examples.odin` (`package <name>`,
one `main` that calls the code on small inputs and asserts something true) plus `FRICTIONS.md` when anything is open.

## 3. What odin-prover refused, in its own words

These are the frictions that are odin-prover's fault, grouped by what a porter runs into. Each is quoted from a real run and
each has a folder under `test/toccata/` where it happened.

### 3.1 Soundness, not friction: two shapes that must be fixed

- **A `pred` and a `proc` with the same name silently drop the callee's postcondition.** Reported from
  `defunctionalization` with `-log-z3` evidence: the same recursive proc came out both spuriously `not proved` and,
  in another run, **vacuously `proved`**. A verifier that can prove a false thing is worth less than no verifier.
  **Fixed on 27 December**: the ambiguity is now refused by name, and `test/wrong` had to rename a procedure it had
  accidentally given the same name as a pred. See `FRICTIONS_AND_FIXES.md`, "surface bugs".
- **A numeric `decreases` in a `pred` is accepted but never unfolded.** Seen in `same_fringe`-adjacent work: a plain
  summing loop with `invariant s == sum_to(a, i)` reports `WRONG ... the return breaks 'ensures result == sum_to(a, n)'`
  on a clause that is true. A `wrong` on a true clause is the mirror image of a false `proved`, and it teaches porters to
  distrust the tool.

Both are recorded here rather than fixed in this pass: they need a reproduction file each and a careful change, and the
port was in flight.

### 3.2 Language gaps, in the order they block a port

| what the Why3 original does | what odin-prover says | what ports do instead |
|---|---|---|
| `~x` on an integer | `NOT VERIFIED: '~' on this type isn't supported` (also `'~' doesn't work on this type` in a pred) | **fixed on 27 December**: `~x` is calculated as `-x-1`, which is what it is in two's complement, and it proves in a body and in a clause |
| `p.next = r` (a field through a pointer) | `assigning to 'next' of something other than a local struct isn't supported`, and the workaround `p^ = Node{...}` gives `anything but a plain name here isn't supported` | keep an index array and model `next` as `map loc loc`, i.e. do not port the algorithm but its data layout. `linked_list_rev`, `schorr_waite`, `list_removal` all stop here |
| `make([dynamic]int, 0)` and `make([dynamic]int, 0, cap)` | `anything but make([]T, n) isn't supported` | fixed slices plus an explicit length |
| `&Disk{3, b.rod}` (a composite literal under `&`) | `'&' on this type isn't supported`, blamed on the **proc line**, so it points at a clause that contains no `&` at all. **The message names the literal now**; the feature is still missing | `new_clone(Disk{3, b.rod})` |
| an enum member in a pred | `'Cte' isn't known here / in the pred 'is_expr'` | plain integers, which loses the type's meaning |
| `let x = e in ...` | `expected an expression. A name for one is 'name := ...' in a line of its own at the beginning of a pred, got 'let'` | hoist the binding to the top of the pred (the suggestion is right, the error reads like a syntax error) |
| a proc called `at` | `a pred can't be called 'at', because that is something built in`, then `expected an operator or end of clause, got 'a'` | rename; the cascade after the real message is the problem |
| a `Zahl` parameter into a struct literal | `it couldn't be tried: the pred 'cons' Odin says: Cannot assign value 'ff_p_x' of type 'i128' to 'int' in a structure literal` | keep the exact integer out of the struct; an Odin type error has leaked through the verifier's own vocabulary |
| writing two slices in one proc | `changing a slice without 'requires is_disjoint(prev, next)'`, then the same for `is_disjoint(prev, s)`, then for `is_disjoint(next, s)` — one pair per run | takes three runs to satisfy, which is a papercut, not a blocker |

### 3.3 Diagnostics that point at the wrong thing

These cost more than the missing feature, because they send a porter looking in the wrong file:

- `NOT VERIFIED in body: 'Marking', because it has the field 't' of a type that can't be in a struct (like a slice)`
  where `t` is a plain `^Node`. The same shape appears in `patience` as `'Cards' ... field 'card'` and in
  `resizable_array` as `'RArray' ... field 'data'`. **Fixed on 27 December**: the message now carries the chain to the
  real cause, `…: 'Node' has the field 'kids', which is a slice`.
- `it couldn't be tried: the pred 'segment' has no body` — the cause is a missing `decreases`, which the verifier knows
  and does not say.
- A `pred` on `^T` stops being usable the moment **any** procedure in the file assigns a field through a pointer: the
  file silently switches representation, and the error is
  `parameter 1 of 'size' has to be 't: ^Node', but 'root' is 'Node'`. Related, `root == nil` then becomes
  `'==' on these types isn't supported`.

### 3.4 The one shape behind most open goals

Four of the unproved ports (`relabel`, `there_and_back_again`, `tower_of_hanoi`, `toy_compiler`) need the same thing:
**a recursive pred that unfolds once across a call, or into another pred**. Why3 gets it from `variant { t }`. odin-prover
unfolds a recursive pred for a concrete argument but not through a call boundary, so a statement about `append`/`take`/
`drop`/`compile`/`compute` cannot be used where the next function needs it. That, not any single missing operator, is
what stands between the current tree and a much higher proved count.

### 3.5 A hard goal has no per-question time limit, and nothing is printed while it burns

`test/toccata/euler001` cannot be verified at all today. The port is 54 lines, and `solve` (three divisions and a
multiplication against a recursing modulo predicate) or the `step_no_multiple` lemma alone is enough to make the run
never come back: with a 240 s cap, `-no-cache` produced an **empty log** — not one line — because the progress output is
buffered, so a porter cannot tell a hang from a slow import. The child's safety net is `limit_seconds(MOST_SECONDS)` in
`jobs.odin`, i.e. 600 s of CPU, and that is what eventually ends such a run.

Two things to change, in this order:

1. **A per-question limit on every path that asks Z3.** `formulas.odin` passes `{"timeout", milliseconds}` for a check,
   `HAS_TIMERS` is `true` so the context-wide 30 s fallback at `formulas.odin:25` is not set, and some questions therefore
   have no limit at all. A budget that exists for `-ask` and for checks should exist for a theorem too.
2. **Flush the line that says what is being proved.** A run that prints `euler001: solve` and then hangs is diagnosable;
   a run that prints nothing is not.

`foveoos11_challenge3`, `just_join`, `isqrt_von_neumann` and `array_most_frequent` hit the same 240 s cap; those are
plausibly hard, but `euler001` and `array_most_frequent` are small programs, so "hard" is not the whole explanation.

### 3.6 The `dynamic_map_internal` panic is still open

`base/runtime/dynamic_map_internal.odin(380:4) panic: unable to insert into a map`, 20 times in one `-all` run of
`isqrt` and 6 times for `verifythis_2016_tree_traversal`, while the verdict itself was complete and correct both times.
It is the panic already described in `WHAT_DID_NOT_WORK.md` §12; this pass adds evidence but no cause. A fresh
`-no-cache` run of `isqrt` with a debug build did **not** reproduce it, so it is intermittent. Do not read a panic line as
a proof result, and do not make it disappear by dropping the log.

## 4. Incidents worth remembering

- **A `perl -i` substitution truncated ten `FRICTIONS.md` files to zero bytes** while a one-line note was being appended
  (`add_list`, `algo63`, `algo64`, `algo65`, `arm`, `assigning_meanings_to_programs`, `checking_a_large_routine`,
  `counting_sort`, `decrease1`, `dfa_example`). They were untracked, so there was no `git` copy. Nine were restored from
  `playground/mistral/toccata-next/<name>/FRICTIONS.md` — their only surviving revision — and `add_list` from a read
  taken earlier in the same session. **Any edit made between the copy into `test/toccata/` and the truncation is lost**;
  the restored files are one to two lines different from the playground revision, which is consistent with being that
  revision plus the new note, but it cannot be proved. Lesson: `git add` a folder before rewriting its files in bulk, or
  write with an editor that does not have `-i`.
- **Eight sessions fetching one host is a denial of service on ourselves.** See §1.2.
- **Five of the eight porting sessions lost a turn** to `Your Mistral sign-in couldn't be checked right now`, and their
  work survived on disk; a session that dies mid-port leaves a folder that parses but has no `FRICTIONS.md`, so the
  acceptance sweep, not the session report, is what tells the truth.
- **A folder with no `main` is not a broken folder.** `disamb` is preds and lemmas only, and `odin run` on it fails with
  `Undefined entry point procedure 'main'`; that is the correct shape for a pure-logic example.
- **Examples that never return.** Three examples hung the first acceptance sweep (`WP_revisited` among them) because the
  ported procedure is a long computation on the chosen input. Every sweep now runs the example under a 30 s cap, and a
  cap that fires is reported as `TIMEOUT`, not as success.

## 5. How to check the whole tree

```sh
sh /tmp/one_folder2.sh <name>        # one folder: verify, then run its example under a cap
cat /tmp/all_names.txt | xargs -P 5 -n 1 sh /tmp/one_folder2.sh
```

The results land in `/tmp/sweep2.tsv` as
`name, exit, proved, notproved, wrong, notverified, panics, runstate, runcode`, with the full log in
`/tmp/sweep_logs/<name>.log`. `runstate` is `runs`, `BROKEN`, `TIMEOUT` or `noexample`.

`sweep2.sh`/`one_folder.sh` are throwaway scripts of this session; the durable command is the one in `README.md`,
`./odin-prover test/toccata -all -jobs:2`. What the throwaway scripts add is the per-folder classification and the caps.
