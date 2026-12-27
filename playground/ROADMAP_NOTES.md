# Roadmap Notes: 1 s / 1000 LoC, ML Strategy Selection, Self-Verification & Odin `core:`

Follow-up notes based on odin-prover's stated goals: minimal clause count (currently ~half of WhyML), **1 s per 1000 LoC**, ML-driven strategy/pattern selection, eventual self-verification, and verifying Odin's standard library (`core:*`).

## 1. Hitting 1 s / 1000 LoC

From `REPORT.md`, the current budget on `test/` (8,024 lines) is:
- Cached: **0.03 s / 1000 LoC**
- Re-prove with `memory.odin` ("again"): **3.1 s / 1000 LoC**
- Cold first proof (no cache): **12–13 s / 1000 LoC**

And `solver.odin` / `memory.odin` make it crystal clear why cold proofs lag:
- **On cold proofs**, most time is wasted on *wrong* strategies, *wrong* invariant candidates, and *timeouts* on hard checks (in our playground runs, `lc026_remove_duplicates_inv` burned 197.9 s of CPU work and `lc003_inv` burned 52 s without succeeding).
- **On warm re-proofs**, `REPORT.md` notes >90% of attempts succeed and ~75% of time is Z3 itself — so ML strategy selection alone will collapse the **cold** gap (13 s -> closer to 3 s), while shrinking the **Z3 queries themselves** is what collapses the **warm** gap (3.1 s -> 1 s).
  - Concrete low-hanging fruit we saw in `-log-z3`: strip redundant `i64` bounds (`-2^63 <= k <= 2^63-1`) from range quantifiers (`0 <= k < lo`), keep lazy cache GC out of single-file runs (`99.4 ms` of `116.4 ms` on `lc034_tools`), and put a tighter work cap / trigger strategy on deeply nested `forall`/`exists`.

## 2. ML-Driven Strategy & Pattern Selection (Right-Sizing It)

odin-prover is *unusually* well set up for learned strategy selection because **`memory.odin` already records the exact labels!** Every cached proof in `Remembered` / `Found_Proof` stores `(check, strategy, variant, is_strict, detours, lemmas, milliseconds)`.

### Key engineering caution: watch the inference budget
With a **1 s / 1000 LoC** target (a typical check takes **2–10 ms** in Z3 — see our `-checks` run on `lc034_tools`), calling a heavy transformer inside the hot loop can easily eat more time than the strategy it saves.

### Practical staged design
1. **Treat `strategies_for` (`solver.odin:679`) as a pure ranking interface** returning `(Strategy, is_strict, detours)` scored by probability of proving within `FIRST_MILLISECONDS` (keeping the hard soundness guardrails deterministic — e.g. `has_facts`, `is_about_requires`, `Small_Examples` never proves).
2. **Start with a tiny, zero-dependency, sub-millisecond model before a transformer:**
   - **Data collection (zero extra infra):** Log `(structural_features_of_check, strategy_attempted, outcome, ms)` across `test/` with `-no-cache` and multiple `-seed`s (note: **failed** attempts are just as valuable as winning `Remembered` rows — otherwise you get survivorship bias!).
   - **Model choice:** With **12 `Strategy` enum values** (and ~hundreds to a few thousand checks in `test/`), a small **gradient-boosted tree / logistic / tiny MLP** over ~30–60 cheap AST/Z3-shape features (recursive? quantifiers? nesting depth? alternation? nonlinear `*`/`/`? floats? reals? bitops? `is_permutation`? map? slice? lemma count? check kind: loop-entry / loop-step / return / bounds / overflow?) runs in **microseconds** in pure Odin, ships as a tiny static weight table (no Python/ONNX runtime in the verifier!), and trains in seconds.
   - **Where a transformer *does* shine:** Predicting *which* **lemmas** (`use`), **invariant templates** (ranking `verifier.candidates` so dead candidates don't waste 50 ms each!), or **sub-patterns** to prioritize — tasks with variable-size, structured AST/text context (like Why3/Coq/Isabelle premise selection, e.g. ENIGMA/Graph2Tac/Magnushammer). Even there, a tiny graph/AST encoder or distilled model trained offline and executed once per *theorem* (not per Z3 retry) preserves the 1 s / 1000 LoC budget.
3. **Never let ML touch soundness:** Just like `memory.odin`, predictions are strictly *hints/ordering*. Fallback deterministic schedule stays behind it (or runs as the second wave) so proofs remain complete and reproducible. Keep `-seed` deterministic and watch `-stable` so learned ordering doesn't mask brittle proofs.

### Biggest win for *both* clause count and cold speed
Look at our `LEETCODE_EXPERIMENTS.md` results:
- Where odin-prover spends 10–50 s today is **not just** choosing among the 12 Z3 `Strategy` values — it's also:
  1. **Ranking invariant candidates** (we saw `lc026_remove_duplicates` spend 23.9 s testing guesses that failed, `lc053` spend 36.3 s).
  2. **Premise/lemma selection** (choosing which subset of lemmas to send to `Unfold_With_Lemmas` — avoids blowing up Z3 instantiation with 55 irrelevant lemmas).
  3. **Detecting "hopeless" quantifier checks early** (`lc026_inv`: 197.9 s of CPU work) to stop retrying and immediately tell the user what invariant/lemma/trigger is missing.

## 3. Preparing for Self-Verification & Odin's `core:*`

Both are awesome long-term goals — and our LeetCode tests already previewed the exact friction points you'll hit:

### For self-verifying odin-prover
- **First fix the compiler & verifier hygiene:** `runs.odin` dangling stack-pointer warnings (`891:2`, `1057:3`), the `-assumptions` SIGSEGV, and `frames.odin:100:58`.
- **Self-verification loves pure, typed data:** Keeping frontend AST distinct from lowered Z3 types (fixing the `is_slice` -> `is_map` aliasing) makes invariants over odin-prover's own data structures far easier to express.
- **Expect heavy use of:** `[dynamic]T` (already decent!), slices inside structs (`REPORT.md` already flags this as #2 in "What to do next" — critical for `Ast_Node`, `Theorem`, `Package`, `Check`), `map[K]V` with **non-`int` keys** (`map[string]T` and `map[^T]U` are everywhere in odin-prover itself), unions + recursive pointer structs (already strong!).
- **Don't try to verify `solver.odin` / Z3 glue first** — start with the pure, self-contained kernel modules: `arena.odin`, `numbers.odin`, `strings.odin`, `rewriting.odin`, or `memory.odin` step encoding/decoding (where bounds, overflow, and round-trip properties give immediate ROI).

### For verifying Odin's `core:*`
- **Highest-value early targets:** `core:math/bits` (needs `u64` in `decreases`, `&=`, `|=`, `~=`, signed `int` bitwise ops, and a `count_ones(x & (x - 1)) == count_ones(x) - 1` axiom/fact!), `core:slice` (you already trust `slice.sort_by`; verifying `binary_search`, `reverse`, `rotate`, `unique`, `equal` plays directly to odin-prover's strengths!), `core:math` (reals/floats are already a superpower!), and `core:strings` / `core:bytes` (once slices-in-structs and rune loops land).
- **Watch out for cross-package `has_maps_in_code()`:** Real `core:*` packages are larger and mix maps, recursive preds, and generics — fixing the `is_slice`/`is_map` collision before scaling to `core:*` will save a ton of debugging pain.
- **Contract-per-`core:`-proc mindset:** Because `REPORT.md` notes odin-prover's biggest strength is keeping clause count ~half of WhyML, verify `core:*` specs with `-mutate` and `-try` from day one — otherwise it's very easy to accidentally ship a fast-proving but slightly too-weak spec for a library function that hundreds of downstream proofs depend on.
