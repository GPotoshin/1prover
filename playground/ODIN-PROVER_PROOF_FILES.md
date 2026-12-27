# Real `.odin-prover` Proof-File Experiments

Following up on your note about keeping proofs in standalone `.odin-prover` files (so real Odin code stays clean and odin-prover tracks moves/drift via `#hash` anchors), we wrote real `.odin-prover` files under `playground/odin-prover_proofs/` targeting:
- Odin's actual stdlib files (`core:math/bits/bits.odin`, `core:bytes/bytes.odin`, `core:slice/slice.odin`)
- odin-prover's actual source files (`../../numbers.odin`, `../../jobs.odin`, `../../proof_files.odin`, `../../report.odin`, `../../main.odin`)
- A safe copied pair (`playground/odin-prover_proofs/tracking/`) to test auto-hashing, code moves, and drift detection.

No files outside `playground/` were edited (odin-prover reads the target `.odin` files read-only and only writes `#hash` updates into the `.odin-prover` file itself).

---

## 1. What worked really well

### `core_bits.odin-prover` (directly against `core:math/bits/bits.odin`)
- **Proved `rotate_left8` and `rotate_left64` directly against Odin's real stdlib** in **3.5 ms each** (**17.3 ms** total on `./odin-prover`, **35.7 ms** on `playground/odin-prover_head` for 1,562 lines!).
- **Auto-populated all three `#hash` anchors** on the first run:
  ```odin
  @(Verify=core:math/bits/bits.odin:rotate_left8#f51e53a133cdf885)
  @(Verify=core:math/bits/bits.odin:rotate_left64#13a7a0e75409d6f0)
  @(Verify=core:math/bits/bits.odin:log2#f8ba995aa3038311)
  ```
- `log2` cleanly reported `NOT VERIFIED: a 'where' with something else than NAME == ... isn't supported`.

### `tracking/proofs.odin-prover` (auto-hash, move, and drift tracking)
1. **Initial run:** Both `clamp_nonneg` and `sum_to` (quadratic Gauss sum!) proved in **239.8 ms**, and odin-prover auto-wrote `#45810d97304b8288` and `#d8d7d26985bdc8dd` into `proofs.odin-prover`.
2. **After inserting a helper above `clamp_nonneg` (moving it down 5 lines) and editing `sum_to`:**
   - `clamp_nonneg` stayed anchored to `#45810d97304b8288` and proved in **16.6 ms**!
   - `sum_to` immediately caught the drift and printed:
     ```
     playground/odin-prover_proofs/tracking/proofs.odin-prover:7: 'sum_to' of playground/odin-prover_proofs/tracking/target.odin has changed since this was written, its hash is 6dd6c13ac49ce564 now. If this is still right for it, delete the old hash
     ```
   - Exited `1` and refused to silently trust the stale hash. That's **exactly** the contract-tracking behavior you want!

---

## 2. Critical Bugs Hit With Real `.odin-prover` Files

### 2.1 Deterministic SIGSEGV (`EXIT=139`) loading `core:slice/slice.odin`
- **Repro:** `playground/odin-prover_proofs/bisect/one_length.odin-prover` (literally 3 lines!):
  ```odin
  package slice

  @(Verify=core:slice/slice.odin:length)
  ensures true
  ```
- Crashes with **`EXIT=139`** on **every** procedure we tried (`length`, `is_empty`, `first`, `last`, `fill`), on **both** `./odin-prover` and `playground/odin-prover_head`.
- Because `core_bytes.odin-prover` and `core_bits.odin-prover` load cleanly, this is almost certainly triggered while loading/scanning the `core:slice` package itself (likely the same kind of polymorphic slice/array bug as `leave_out_a` in `COLLECTIONS_AND_SELF_FORMALISATION.md`!).

### 2.2 Deterministic SIGSEGV (`EXIT=139`) loading odin-prover's own `package main`
- **Repro:** `playground/odin-prover_proofs/bisect/self_no_leave_out.odin-prover`:
  ```odin
  package main

  @(Verify=../../../numbers.odin:is_inside)
  ensures result == (b.low <= a.low && a.high <= b.high)

  @(Verify=../../../proof_files.odin:line_in_file)
  requires source != nil && line >= source.first_line
  ensures result >= 1
  ```
- Crashes with **`EXIT=139`** on **both** `./odin-prover` and `playground/odin-prover_head`, even *without* referencing `jobs.odin:leave_out` — because targeting any file in odin-prover's root loads all of `package main` (which includes `jobs.odin` and its polymorphic `leave_out`).
- **Implication:** Until that package-load SIGSEGV is fixed, standalone `.odin-prover` proofs **cannot** target odin-prover's own `package main` or `core:slice/slice.odin` at all.

### 2.3 False-positive `is_disjoint` on read-only `core:bytes` procs
- `core_bytes.odin-prover` loaded and ran in **36.0 ms**, then rejected all three read-only functions:
  - `core:bytes/bytes.odin:103: equal`: `changing a slice without 'requires is_disjoint(a, b)', because they may overlap, isn't supported`
  - `core:bytes/bytes.odin:155: has_prefix`: `changing a slice without 'requires is_disjoint(s, prefix)'...`
  - `core:bytes/bytes.odin:159: has_suffix`: `changing a slice without 'requires is_disjoint(s, suffix)'...`
- Fixing the overly conservative `is_disjoint` check on non-mutating slice procs will immediately unlock `core:bytes` specs!

### 2.4 Line-level anchor `@(Verify=target.odin:sum_to:3)` was NOT auto-hashed
- In `playground/odin-prover_proofs/tracking/proofs.odin-prover`:
  - `clamp_nonneg` and `sum_to` received `#hash` anchors automatically on the first run.
  - `@(Verify=target.odin:sum_to:3)` (pointing at `for i in 1..=n {`) stayed **un-hashed** with no warning or error!
- Also, note that `proof_files.odin:375` calls `write_place(block)` when `block.hash == ""`, and `sum_to`'s `slowest check` showed odin-prover *inferred* `invariant Zahl(result) * 2 == Zahl(n) * (Zahl(n) + 1), for what is returned after it, up to i` — so it's worth checking why `:3` didn't receive its hash (and warning if a `:line` block isn't attached/hashed!).

### 2.5 Cache miss on unchanged `.odin-prover` rerun
- Running `playground/odin-prover_head playground/odin-prover_proofs/tracking` a **second time with zero edits** re-proved both `clamp_nonneg` and `sum_to` (145.3 ms) instead of hitting the cache. Worth checking whether `.odin-prover` files (especially one with an un-hashed `:3` line anchor) bypass the theorem cache!

### 2.6 Minor UX note on `.odin-prover` drift message
- When `sum_to` changed, odin-prover printed:
  `'sum_to' of ... has changed since this was written, its hash is 6dd6c13ac49ce564 now. If this is still right for it, delete the old hash`
- Super clear! Even nicer for the "keep track of what moved where" goal: when a **non-trusted** procedure's hash changes, could odin-prover optionally print a one-line diff hint (or keep a flag like `-reprove-changed`) so users don't have to manually delete hashes in 20 blocks during a big refactor? (For `trusted` blocks, definitely keep requiring manual review!)

---

## Repro files created

- [core_bits.odin-prover](odin-prover_proofs/core_bits.odin-prover) — proves `rotate_left8` & `rotate_left64`, auto-hashed!
- [core_bytes.odin-prover](odin-prover_proofs/core_bytes.odin-prover) — hits false-positive `is_disjoint` on `equal`, `has_prefix`, `has_suffix`.
- [core_slice.odin-prover](odin-prover_proofs/core_slice.odin-prover) & [bisect/one_length.odin-prover](odin-prover_proofs/bisect/one_length.odin-prover) — 3-line SIGSEGV repro against `core:slice/slice.odin`.
- [self_odin-prover.odin-prover](odin-prover_proofs/self_odin-prover.odin-prover) & [bisect/self_no_leave_out.odin-prover](odin-prover_proofs/bisect/self_no_leave_out.odin-prover) — SIGSEGV repro against odin-prover's own `package main`.
- [tracking/proofs.odin-prover](odin-prover_proofs/tracking/proofs.odin-prover) & [tracking/target.odin](odin-prover_proofs/tracking/target.odin) — auto-hash, move, and drift tracking test.
