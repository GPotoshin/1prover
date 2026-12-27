# odin-prover's own `leave_out_int`

`leave_out_int` is the pure kernel of odin-prover's test-choice logic, copied from `playground/self_formalisation/leave_out_int`. It is a useful self-formalisation example because it builds a dynamic slice with `append`, shrinks it with `pop`, searches a slice, and returns a sub-slice.

The claim is deliberately small:

```text
requires is_disjoint(all, without)
requires len(without) <= len(all)
requires forall k in 0..<len(without) :: exists j in 0..<len(all) :: all[j] == without[k]
ensures len(next) == 0 || (len(next) >= 1 && len(next) <= len(without) + 1)
```

That is enough to prove the procedure without inventing a full model of the test scheduler. The `main` exercises five cases: the middle element with and without removal, the last element, an empty `without`, and an empty `all`.

## Result

```text
test/self_formalisation/leave_out_int/leave_out_int.odin   469.3 ms  1 proved
1 file, 1 procedures and lemmas: 1 proved
```

Strict `-without:examples,lemmas` is also 1/1. `try.sh` reports `1 right and proved, 0 false and not proved`.

## Why it is here

This is evidence about odin-prover's own kernel, not a proof of the whole executable. It shows that dynamic-array `append`/`pop` and a returned sub-slice are modeled well enough for a real helper, with a contract that does not depend on the implementation's private state. It is also a regression for the `leave_out_int` shape that previously exposed the `old`/slice interaction.

Command:

```sh
odin run test/self_formalisation/leave_out_int -out:/tmp/leave_out_int
ODIN_PROVER=<current-binary> sh playground/opus_codex/try.sh test/self_formalisation/leave_out_int
```
