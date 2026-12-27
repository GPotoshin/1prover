# Odin `core:` Library `.odin-prover` Sweep (259 Packages)

Automated `.odin-prover` sweep across **all 259 non-test/non-example packages** in Odin's stdlib (`/usr/local/Paquets/odin-macos-arm64-nightly+2026-12-01/core/`), plus real functional `.odin-prover` proofs for the most promising stdlib packages.

- Runner: [sweep.py](core_sweep/sweep.py) (re-runnable anytime!)
- Analyzer: [analyze.py](core_sweep/analyze.py)
- Raw results: [results.json](core_sweep/results.json)
- Generated `.odin-prover` files: `playground/core_sweep/files/` (259 files)
- Real functional proofs: `playground/core_real_proofs/`

---

## 1. Headline Numbers (259 `core:` packages, `ensures true`, 10 s timeout)

| Outcome | Count | % |
|---|---:|---:|
| `not verified` (clean rejection) | 168 | 64.9% |
| **`SIGSEGV` (`EXIT=139`)** | **60** | **23.2%** |
| `unknown` (special errors / missing target / sort mismatch) | 20 | 7.7% |
| `proved` out-of-the-box | 8 | 3.1% |
| `TIMEOUT` (>10 s) | 3 | 1.2% |
| **Auto-hashed `.odin-prover` files** | **194 / 259** | **74.9%** |
| **Median elapsed time (non-timeout)** | **43.4 ms** | — |

That median **43.4 ms** load+anchor+check time across full real Odin stdlib packages is awesome!

---

## 2. Real Functional `.odin-prover` Proofs Achieved (Zero Manual Invariants!)

All proved directly against the **unmodified Odin stdlib**, with auto-populated `#hash` anchors:

| Stdlib file | Procedures proved | Wall time | Notes |
|---|---|---:|---|
| [utf16.odin-prover](core_real_proofs/utf16.odin-prover) → `core:unicode/utf16/utf16.odin` | `is_surrogate`, `decode_surrogate_pair`, `encode_surrogate_pair`, **`encode`** (full loop!) | **73.6 ms** (0.4 s / 1000 LoC) | **4/4 proved automatically!** Including bounds safety on `d` inside `encode`'s `switch` + `break loop`. |
| [bzip2.odin-prover](core_real_proofs/bzip2.odin-prover) → `core:compress/bzip2/compress.odin` | `compress_bound` | **69.2 ms** (27.2 ms work) | Exact `Zahl` formula + no-overflow proof. |
| [shoco.odin-prover](core_real_proofs/shoco.odin-prover) → `core:compress/shoco/shoco.odin` | `compress_bound` | **19.4 ms** (10.1 ms work) | Caught implicit overflow precondition (`<= max(int) / 2`). |
| [scanner.odin-prover](core_real_proofs/scanner.odin-prover) → `core:text/scanner/scanner.odin` | `position_is_valid` | **12.9 ms** (2.2 ms work) | Trivial struct field check. |
| [core_bits.odin-prover](odin-prover_proofs/core_bits.odin-prover) → `core:math/bits/bits.odin` | `rotate_left8`, `rotate_left64` | **17.3–35.7 ms** (3.5 ms work each) | Exact bitwise rotation specs. |

**Total: 9 real Odin `core:` procedures proved directly via standalone `.odin-prover` files, with zero manual invariants and zero changes to Odin's stdlib!**

*(Also proved `ensures true` out-of-the-box: `compress/deflate:log2`, `crypto/legacy/md5:init`, `encoding/uuid:stamp`, `text/table:ascii_width_proc`.)*

---

## 3. Crash & Correctness Bugs Found Across `core:`

### 3.1 `60 / 259` packages deterministically SIGSEGV (`EXIT=139`)
- **Key clue:** At least 6 packages (`container/bit_array`, `diff`, `dynlib`, `slice`, `thread`, `time/datetime`) got **`hashed=True` BEFORE crashing** — meaning they passed parsing & `.odin-prover` hashing and crashed during verification/type-loading!
- **Representative non-`rexcode` crash packages:**
  - `archive`, `archive/sevenz`, `archive/tar`, `archive/zip`
  - `container/avl`, `container/bit_array`, `container/rbtree`
  - `crypto/_bigint`, `crypto/cert_store`, `crypto/noise`, `crypto/rsa`, `crypto/tls`, `crypto/x509`
  - `diff`, `dynlib`, `encoding/cbor`, `encoding/json`, `encoding/xml`, `flags`
  - `image`, `image/jpeg`, `nbio`, `net`, `odin/parser`, `odin/tool-format`, `os`
  - `slice`, `sort`, `testing`, `thread`, `time/datetime`, `time/timezone`, `unicode/tools`
  - *(Plus 27 `rexcode/*` packages — full list in [results.json](core_sweep/results.json).)*
- **Recommendation:** Fix whatever single/few nil-derefs cause those 60 crashes first (likely a small number of shared patterns in `packages.odin` / `types.odin` / polymorphic slices — recall `leave_out_a`!), and make the loader resilient so an unrelated broken proc in a package doesn't crash verification of a simple proc in the same package!

### 3.2 Real Z3 sort mismatch in `core:strconv/decimal`
- **Repro:** `playground/odin-prover_head -no-cache playground/core_sweep/files/strconv__decimal.odin-prover`
- **Output:**
  ```
  Error: Sort mismatch at argument #2 for function (declare-fun <= (Int Int) Bool) supplied sort is (_ BitVec 8)
  core:strconv/decimal/decimal.odin:23: NOT VERIFIED in set: odin-prover or Z3 crashed
  ```
- Also note: the Z3 stderr/stdout text corrupted the `-json` output (non-JSON line printed before JSON!).

### 3.3 `core:math/*` blocked by constant shadowing (`'e'`) AND `collections/core/math/rand`
- **8+ core math packages** (`math/big`, `math/cmplx`, `math/ease`, `math/fixed`, `math/linalg`, `math/linalg/glsl`, `math/linalg/hlsl`, `math/rand`, plus `sync/chan` and `sys/linux/uring`) failed with:
  ```
  : 'e' is a constant of the package and also a variable in here, that isn't supported
  ```
  Because `core:math` defines Euler's constant `e` (or similar package constants) and local variables/params shadow it!
- **`math/big` and `sync/chan`** also reported:
  ```
  : the package in /Users/giorno/projects/odin-prover/collections/core/math/rand is broken
  ```
  And running `math/big` **without** `-json` produced **`EXIT=139` (SIGSEGV)**!
- Fixing **package-constant shadowing** immediately unblocks the entire `core:math/*` family!

### 3.4 Missing target procedure in `.odin-prover` exits `0`!
- In 7 `sys/` packages where the regex picked a type alias instead of a proc (`sys/darwin/CoreGraphics`, `CoreText`, `DiskArbitration`, `FSEvents`, `IOKit`, `ObjectiveC`, `sys/windows`), odin-prover printed:
  ```
  : there is no procedure 'IMP' in .../objc.odin
  ```
  **and exited with code `0` (`rc=0`)!** That should definitely exit non-zero (and include `file:line` before `:`).

### 3.5 Performance outliers & timeouts
- **3 timeouts (>10 s):** `rexcode/isa/ppc:decode`, `rexcode/isa/ppc/tablegen/generated:w`, `rexcode/isa/ppc/tools:main`.
- **Slow loads (>1 s):** `rexcode/isa/arm64/tablegen/generated:w` (**9.49 s** for 35 lines!), `rexcode/isa/x86/tablegen/generated:w` (**7.12 s** then SIGSEGV), `rexcode/isa/x86/tools:build_operand` (**6.50 s** then SIGSEGV), `rexcode/isa/x86:canonical_mnemonic` (**6.43 s**), `rexcode/isa/arm64/tools:main` (**4.31 s**), `rexcode/isa/arm64:is_valid_bitmask_imm` (**3.96 s**).
- Note: Even a tiny proc in a package with huge generated tables takes seconds because the whole package is loaded/analyzed eagerly.

---

## 4. Top `NOT VERIFIED` Categories Across `core:`

| Count | Category | Example |
|---:|---|---|
| **165** | `"a type other than int, bool, string, u8 to u64, f32, f64, ... isn't supported"` *(doesn't name the type!)* | `bufio` |
| **19** | Struct has unsupported field (`'Relocation'`, `'Context'`, `'State'`, `'Buffer'`, `'Allocator'`, etc.) — always says `(like a slice)` even when it's `i128` / `distinct` / `proc` / `rawptr`! | `rexcode/isa/arm32`, `bytes`, `crypto/aead` |
| **12** | Calling external proc without clauses in `collections/` | `crypto/_chacha20/simd256` |
| **10** | Package constant shadowed by local variable (`'e'`, `'Y'`, `'S'`) | `math/big`, `math/linalg`, `mos6502` |
| **6** | Unsupported `where` clause (e.g. `intrinsics.type_is_*`, `N >= 0`) | `container/pool`, `slice`, `math/bits` |
| **3** | False-positive `is_disjoint` on read-only slice procs | `bytes`, `crypto`, `crypto/kmac` |
| **2** | `ODIN_ARCH` / compile-time constant not recognized | `crypto/_aes/hw` |
| **2** | `collections/core/math/rand` reported broken | `math/big`, `sync/chan` |
| **2** | Loop in helper proc without clauses | `path/slashpath` |
| **1 each** | `---` uninitialized value (`crypto/_aes/ct64`), `0xffffffffffffffff` (`crypto/_fiat`), `assigning to 'prev' of something other than a local struct` (`container/intrusive/list`), `proc(...)` literal (`crypto/_edwards25519/tools`) | — |

---

## 5. Checklist to Make `.odin-prover` & `core:` UX Truly Flawless

1. **Lazy per-procedure loading (biggest architectural win for `core:` & self-verification!):**
   Today, `@(Verify=core:slice/slice.odin:length)` loads and validates the *entire* `core:slice` package (and `rexcode/isa/ppc` times out even for `ensures true`, and `self_no_leave_out.odin-prover` crashes on `jobs.odin`!). If `.odin-prover` verification only lowers/type-checks the **target procedure and its transitive callees**, 90% of unrelated package failures, timeouts, and crashes vanish overnight!
2. **Name the exact offending type & location in errors:**
   Instead of `"a type other than int, bool, ... isn't supported"` (165 hits!) and `"(like a slice)"` (35+ hits!), print `"the type 'rawptr' (at foo.odin:42) isn't supported"`. Same for `file:line` on `there is no procedure ...` (and exit `1`!).
3. **Never let Z3/raw stderr corrupt `-json` stdout:**
   `strconv/decimal` leaked `Error: Sort mismatch...` straight into stdout when `-json` was enabled.
4. **Support package-constant shadowing** (`'e'`, `'Y'`, `'S'`) — immediately unlocks `core:math/*`.
5. **Fix the top small blockers:** false-positive `is_disjoint`, `where intrinsics.type_is_*`, `distinct` scalar types (`time.Duration`, etc.), `size_of(T)`, `i128`/`u128`, `---`, `0xffffffffffffffff`, and auto-hashing `:line` anchors in `.odin-prover`.
6. **Keep `sweep.py` as a regression gate:**
   Re-running `python3 playground/core_sweep/sweep.py && python3 playground/core_sweep/analyze.py` takes ~90 seconds and immediately measures progress on `SIGSEGV: 60 -> 0`, `TIMEOUT: 3 -> 0`, and `proved` count across Odin's entire standard library!
