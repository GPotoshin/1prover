# Unsupported control-flow probe

`odin run playground/mistral/control_unsupported -thread-count:2` passes. With the F2 binary, `flag`, `present` and `next` are proved. These six must remain `NOT VERIFIED`, rather than being reordered or recursed on:

- `right_and`: operator on the conditional right side of `&&`.
- `conditional`: operator in a ternary branch.
- `order_after_call`: operator after an ordinary call that Odin evaluates first.
- `compound`: operator in the right side of `&&=`.
- `lhs`: operator in an assignment target.
- `stale_read`: an earlier identifier would be read after a later operand mutates it.

```sh
odin build . -extra-linker-flags:"-lc++" -debug -out:playground/mistral/odin-prover-f2
codesign -s - -f playground/mistral/odin-prover-f2
playground/mistral/odin-prover-f2 playground/mistral/control_unsupported -all -no-cache -jobs:2
```
