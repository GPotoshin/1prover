# What was in the way

Notes from porting [dfa_example](https://toccata.gitlabpages.inria.fr/toccata/gallery/dfa_example.en.html), mirror source:
https://github.com/kit-ty-kate/why3/blob/master/examples/dfa_example.mlw (module DfaExample). A two-state DFA over {0, 1} accepts
the words ending with a 1, read from a mutable stream by two mutually recursive procedures.

**What was ported.** `type char = Zero | One` is `Char :: enum { Zero, One }`. The stream (`type stream model { mutable state: list
char }`) is `Stream { state: ^Node }` over a linked list as in the source, and `get` keeps its ensures; the global `input` is a
parameter `s: ^Stream` here, as in `cursor_examples`, and `option char` is `(c: Char, ok: bool)`. `astate1` and `astate2` are
mutually recursive as in the source, with their ensures and their variant. The meaning of `r1 = (0|1)*1` and `r2 = Epsilon | r1` is
the preds `in_r1` and `in_r2`, and the four lemmas `zero_w_in_r1`, `one_w_in_r1`, `zero_w_in_r2`, `one_w_in_r2` are ported.
`main()` runs both states over 9 words (empty, single letters, ending with 0 or 1, longer words) against the direct
characterization, checks that the whole word is read, and checks `get` letter by letter including the end of the word.

**Clauses and LOC.** `dfa_example.odin` is 129 lines. 19 handwritten clause lines, no invariants, no ghosts: 3 preds (`in_r1`,
`in_r2`, `length`), 4 lemmas with 1 requires + 1 ensures each, 2 ensures for `get`, and per state 1 requires + 1 ensures +
1 decreases. The Odin code itself is unchanged from the first port; every fix below is a clause.

**odin-prover result.** `ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/toccata-next/dfa_example`:

- `odin run` prints `ok`, exit 0.
- `odin-prover -all -no-cache -jobs:2`: **1 file, 7 procedures and lemmas: 7 proved** (77 ms for 129 lines) — `zero_w_in_r1`,
  `one_w_in_r1`, `zero_w_in_r2`, `one_w_in_r2`, `get`, `astate1` (23.7 ms), `astate2` (22.4 ms). No WRONG, nothing not proved.
- The same with `-without:examples,lemmas`: **7 right and proved, 0 false and not proved, right but not proved: none**.

**What it took to get there** (baseline was 5 proved, `astate1`/`astate2` WRONG with `s = nil` at the dereference in `get`):

1. **The nil stream.** The runner of the code tries `s = nil` for a `^Stream` parameter, and the real code dereferences `s.state`
   in `get`, so the run stops and the claim is WRONG. The obvious `requires s != nil` does not parse: a pointer that is written
   through (here `s`, because `get` advances it and the states call `get`) is read by odin-prover as *the variable of its caller,
   never nil*, and the clause parser rejects comparing that with nil ("'s' is Stream and 'nil' is Nil"). What works is a requires
   that reads the stream: `requires s.state == s.state`. Symbolically it is trivially true (the model already treats a changed
   pointer as never nil); concretely the compiled requires dereferences `s`, so an input with `s = nil` stops inside the requires
   filter and is rejected instead of run. This is the same shape as `ring_buffer`'s `requires ... r.count < len(data)`. It is
   vacuous as a formula and only earns its place as the nil filter — the one clause here that says less than it looks.
2. **The mutual recursion.** With nil excluded, the four return-after-call checks were still NOT PROVED: at each recursive return
   the proof only knows the callee's ensures, and the four lemmas could not be used because their `requires z != nil` had no
   fact behind it. `get` only returns `ok` when the word at its entry is not nil, so its ensures now says so:
   `ensures ok ==> old(s.state) != nil && c == old(s.state).c && s.state == old(s.state).next` (strengthened, nothing removed).
   With that fact the four lemmas bridge each state to the other, and odin-prover proves the mutual recursion modularly, each state
   from the other's ensures. Result at this point: 7 proved, *2 if they terminate*.
3. **Termination.** The original's `variant { length input.state }` is now `decreases length(s.state)` on both states, with a
   `length` pred over the word as in `dyck`. Every recursive call happens after `get` has consumed one letter, so the measure
   drops by one; with the `old(s.state) != nil` fact from (2) the drop is provable. Result: 7 proved, full stop.

**What was not ported, and why.**
- The regexp theory (`clone import regexp.Regexp`: the type `regexp`, `mem`, the constants `r0`/`r1`/`r2`) and the lemmas
  `nil_notin_r1`, `all_in_r0`, `ends_with_one`. The preds state directly what `ends_with_one` proves: `in_r1(w)` iff `w` ends with
  a `One`, `in_r2(w)` iff `w` is empty or ends with a `One`. A recursive `mem` over a regexp union (`Star` needs a split of the
  word) is beyond what the clauses can say today.
- The four lemmas are stated over a cons cell (`z != nil && z.c == ... && z.next == w`) because the clause language has no `Cons`
  constructor; the source quantifies over `w` and builds `Cons c w`.

**Remaining limitations.**
- The `requires s.state == s.state` on the two states is the nil filter described above; it is true but vacuous, and it is the
  price of handing the stream on as a mutable pointer parameter instead of a global. A port that passes the unread word itself
  (`^Node`, checked against nil before every dereference) would need no such clause.
- The stream is a parameter rather than the original's global `input`, and `option char` is `(c, ok)`; both are idiomatic Odin
  renderings, documented here so the contract can be compared with the source.

- **`examples.odin`**: the runnable check (`main` and the helpers only it needs) lives in `examples.odin`, so `dfa_example.odin` is the port and its clauses only. `odin run test/toccata/dfa_example` exits 0 and `odin check` sees nothing but the verified code.
