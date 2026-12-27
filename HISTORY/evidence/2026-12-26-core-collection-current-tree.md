# `collections/core` against the current tree — 2026-12-26

No `./odin-prover` existed, so the current source was built to a separate path. The user's `./odin-prover`
and the worker binary `playground/mistral/odin-prover-f2` were not replaced.

## Build

```sh
odin build . -out:/tmp/odin-prover-mistral-new -extra-linker-flags:"-lc++" -debug
codesign -s - -f /tmp/odin-prover-mistral-new
```

Build succeeded. It emitted the known stack-pointer warnings in `calls.odin`,
`procedures_in_clauses.odin`, `statements.odin`, `types.odin`, and `definitions.odin`.

**This is a pre-O-014 baseline.** It was built at 23:38; Opus O-014 arrived at 23:41 and the
sources changed at 23:42 for four false-proof fixes and in-progress `known_calls.odin` work.
O-014 warns that the current sources can prove less until that work is finished. Do not use this
run as a statement about the latest tree.

Binary SHA-256:
`16953c406dba68a2949b871a70420a5d7d09d1124878f2c7a20f25b298352c41`.

## Run

```sh
HOME=/tmp/odin-prover-new-home /tmp/odin-prover-mistral-new collections/core \
  -all -no-cache -jobs:2 -times
```

```text
22 files, 64 procedures and lemmas: 49 proved, 13 trusted, 2 not verified
2.73 s, 1654 checks for 373 lines, 7.3 s per 1000
3.78 s of work on 2 processes at once
```

Strict `-without:examples,lemmas`: same 49 proved / 13 trusted / 2 not verified, 2.14 s.
No `_wrong … proved` line.

`ODIN_PROVER=/tmp/odin-prover-mistral-new sh playground/opus_codex/try.sh collections/core` reports:

```text
== 49 right and proved, 0 false and not proved, right but not proved:
   _unix_type_bits _dos_attributes_from_unix
```

Old worker binary `playground/mistral/odin-prover-f2` on the same folder: identical verdicts,
49 proved / 13 trusted / 2 not verified, 2.96 s. The current build is not a semantic
improvement for this collection.

## Trusted (13)

- `core:math/bits`: `add_u64`, `sub_u64`, `mul_u64`, `div_u64`
- `core:math`: `exp_f64`, `sqrt_f64`, `ln_f64`, `log2_f64`
- `core:math/rand`: `int_max`, `int_range`
- `core:slice`: `swap`
- `core:slice/sort`: `sort_by_runtime`, `sort_by_constant`

## Not verified (2)

`core:archive/internal.odin:54: _unix_type_bits` and
`core:archive/internal.odin:67: _dos_attributes_from_unix` are blocked by
`Entry_Type :: enum u8` (`core:archive/common.odin:46`), which is reported as
`the type 'Entry_Type' isn't supported`. This is not simply the enum backing-type limitation:
an isolated `enum u8` package with the same shape proves (`identity` and a switch over the
members). The blocker is in the archive package context, where the type is not resolved.
F8 on the task board is adjacent, but the minimal repro is the archive package, not `enum u8`
alone.

## Interpretation

The 49 real proofs all pass, including `core:slice` fill/reverse/search/prefix/suffix,
`core:strings`, `core:strconv/decimal`, `core:bytes`, `core:math/bits` rotates, and
`core:unicode/utf16`. The collection is **not fully formally verified** in the strong sense
because 13 contracts are trusted assumptions and 2 procedures never enter the prover.

To call it full, first support `enum u8`, then replace or justify the 13 trusted contracts.
The two sort implementations and `swap` are the most valuable trusted gaps to close.
