# Which arithmetic judgments can we trust?

26 December 2026. All machine results below use 64-bit Odin. This audit covers integer casts, shifts, default arguments, conversion boundaries and a few rules for using lemmas. Floats, pointers and most combinations of widths remain open; basic `f32` and same-width `transmute` cases are included.

## A wrong interval can prove a false postcondition

For every byte x, (int(x) + 256) >> 8 is 1. Subtracting 2 gives -1, so conversion to u8 gives 255. In [shift](shift/check.odin), the old verifier accepted both 255 and -1 for identical computations. The same issue in the opposite direction let it prove both 0 and 256. Compiled Odin checked both signs for every byte.

[The shift rule](../../values.odin#L448) had carried the range 256 through 511 past the shift. Subtraction changed that to 254 through 509. [The cast](../../numbers.odin#L104) could then skip its check for a negative input. The fix shifts both endpoints. For a finite signed int, shifting by 63 or more always leaves the sign. For an unbounded operand the rule makes no new range claim. Both correct results now prove, and the two false claims fail.

## A known value can still have a machine type

[Typed shifts](edge/check.odin) of a local int holding 1 give min(int) at 63 bits and zero at 64 bits. The reviewed build proved [both were positive](left/check.odin). Yet the untyped Odin expression [(1 << 64) >> 63](constant/check.odin) really is 2. Treating every known input as a literal or wrapping every literal caused a false proof in one of these examples.

A [trial patch](../opus_codex/patches/left_shift.patch) passed the focused suite and Toccata multiprecision (21 proved and 4 trusted). It declines some ambiguous expressions. It is separate from the right-shift fix. Opus is handling the general solution in the evaluator. Retain the source type through constant folding and make exact arithmetic explicit at the boundary with Odin.

## A default keeps its source type

The [defaults suite](defaults/defaults.odin) checks an untyped parameter default `r := 'a'`. Odin gives the parameter rune type, so `int(r + 2147483600)` wraps to `-2147483599`; the verifier must not prove the unwrapped value `2147483697`. The suite also checks the correct result, an omitted argument, a boolean default and an explicitly typed `int` default. Its six verdicts are part of the script below. [rune.mm](defaults/rune.mm) contains the independent one-wrap inequality used by the regression.

## Conversion boundaries

The [conversions suite](conversions/check.odin) adds 20 verdicts for `Nat`, `Zahl` and `int` at lemma and pred application, `Nat` stored in structs and lists, a `u8` constant expression, `f32` conversion and same-width `transmute`. Each false claim has a `_wrong` name; the machine cases also have compiled Odin assertions. The normal run and both no-example modes produced eight positive proofs and twelve unproved false claims, with no false proof. See [the conversion notes](conversions/README.md) for the individual boundaries and the exact-real runner limitation.

## Reproduce the checks

From the repository root, build a fresh odin-prover and run the [audit script](check.sh).

```sh
make
sh playground/type_audit/check.sh ./odin-prover
```

The script executes Odin assertions first. It then checks 72 odin-prover verdicts, including ten automatically reversed cast contracts, six default-argument verdicts and twenty conversion-boundary verdicts. A name ending in _wrong must remain unproved. The script exits with failure if a verdict changes or disappears. The snapshot with only the right-shift fix had four discrepancies, all in the two pairs of typed left shifts. The trial build had none.

The [logic checks](logic/check.odin) support keeping separate domains. Adding one strictly increases a Zahl. The same claim fails for int at its maximum. A theorem restricted to Nat cannot establish that an arbitrary int is nonnegative. Subtraction on a Nat input can still give a negative result. Keep the distinction between an input domain and the type of the operation. For diagnostics, print which arithmetic a mixed expression uses and where conversion takes place.

## Independent Metamath check

[wrap.mm](wrap.mm) adds two proofs and no axioms. The first proves that reducing an integer twice modulo the same positive integer gives the first remainder. The second proves that division by a positive real followed by floor preserves order. Apply it to each end of an interval with divisor 2 raised to the shift count. These are mathematical checks. The Odin implementation, its type selection, translation to Z3 and the validity of incoming bounds still need testing.

The local set.mm had SHA-256 fd6d00168ded9a389b3945f55c697783fdf5d2694735578efa22997df0ce9ea3. [Full verification](results/metamath.txt) passed. This is optional and separate from odin-prover.

```sh
dir=$(mktemp -d)
cat /usr/local/Paquets/metamath/set.mm playground/type_audit/wrap.mm > "$dir/audit.mm"
(cd "$dir" && printf 'read audit.mm\nverify proof *\nexit\n' | metamath)
```

## Benchmark on the same test snapshot

Each run used a fresh home and test -no-cache -jobs:2 -all -times. The snapshot predates test/primitive_recursion. It includes test/wrong and the two known failing root examples. odin-prover counted 9,835 lines. The runs exited 1 as expected for this corpus. Other work overlapped both release runs. Treat the times as observations only.

| Build | Proved | Not proved | Checks | odin-prover elapsed |
| --- | ---: | ---: | ---: | ---: |
| [Release](results/run.txt) | 601 | 116 | 16,526 | 171.82 s |
| [Same release with -untrained](results/fallback.txt) | 598 | 119 | 16,341 | 251.86 s |
| [Later development build with right-shift fix](results/post.txt) | 601 | 116 | 16,485 | 185.37 s |

All 717 named proof outcomes matched between the first and last runs. The fallback missed decode and decode_encode in Toccata base64 and bubble_sort in Why3. The other 11 entries were trusted. Counts include conditional proofs.

**Two false proofs are included in every row.** Both swapped_wrong and swap_wrong in test/wrong/loops.odin were marked proved, despite a two-element swap refuting them. Neither proved in isolation. Opus is investigating induction. Keep the whole-package run in regression checks. Also check the generated runtime for name collisions. The local max shadowed max(int), and two same_place_wrong declarations prevented some examples from running.
