# False mutations of the modular counting_sort proof

This folder is a soundness check, not a port to integrate. It copies the verified modular source and adds two intentionally false lemmas; all 11 true procedures/lemmas remain unchanged.

## False claims

1. `count_equal_write_wrong` says a write increases `count_equal` by **1 unconditionally**. The true lemma adds `1 if v == f else 0`.
2. `counts_give_permutation_wrong` adds `len(a) == 0` to the permutation bridge's conclusion. The premises permit nonempty equal slices.

Both names end in `_wrong`, so `try.sh` checks that neither is proved.

## Normal run

Command, under `quiet.sh`:

```sh
odin run playground/mistral/counting_sort_modular_wrong -thread-count:2
ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/counting_sort_modular_wrong
```

Runtime printed `ok`. Normal odin-prover reported **11 proved, 2 not proved** and rejected both mutations with concrete counterexamples:

- `count_equal_write_wrong`: `a = [0], j = 0, v = 1, f = 0`.
- `counts_give_permutation_wrong`: `a = [4], b = [4], k = 5`.

Summary: **11 right and proved, 2 false and not proved, right but not proved: none**. Full output: `try_sh.log`. The false lemmas changed proof-search ordering and timings, so this 12.30 s run is not a speed comparison for the true-only source.

## Strict focused runs

Each false lemma was also run alone with a fresh `HOME`, `-without:examples,lemmas -no-cache -jobs:2`, and a 40-second timeout:

- `count_equal_write_wrong`: **NOT PROVED**, 1.05 s work; no false proof.
- `counts_give_permutation_wrong`: **NOT PROVED**, 124.1 ms work; no false proof.

Exact output: `strict_false_lemmas.log`. The full strict `try.sh` round emitted no `_wrong … proved` line and no `STOPPED` line; this does not claim that every true procedure proved in strict mode.

## Result

The new modular lemmas did not prove either false mutation in the normal or focused strict checks. This is evidence against an immediate unsoundness in those two interfaces, not a proof that the verifier is correct in general. Nothing from this folder is integrated into `test/`.
