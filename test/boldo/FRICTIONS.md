# boldo

What is in each port is in the [README](README.md).

## Still open

- `malcolm1` is not proved: maybe the return breaks 'ensures result == 2'
- `dekker` is not proved: maybe the return breaks 'ensures #Real(x*y == xy + result)'

## What the open ones need

- **Dekker** depends on `hx` having 27 bits and `tx` 26. With numbers a rounding is only known by the size of its error, and that is not enough to show that `hx*hy` has none. With the bits, four products of `f64` are too much for Z3. A fact like "a product of a float with 27 bits and one with 26 is exact" is missing.
- **Malcolm** ends because `2^53 + 1 == 2^53`. The clause means that now, but the loop needs an invariant that says "A is a power of two", and the bits don't keep it.
- **The bound for `triangle`**: each factor has a small relative error, and that these add up in a product and halve in a root isn't found without help.

## Smaller things, from porting

- **No hex float literals.** `-0x1p-45` and `0x1.90641p-45` from the ACSL sources do not parse in Odin
  (`expected ')' after argument list, got 'identifier'`). The ports use the decimal values
  `2.842170943040401e-14` and `4.4452316176959994e-14` with the hex form in a comment.
- **`then ... else` is not clause syntax.** `a if c then b else d` parses in Odin but the clause parser wants
  `(b if c else d)`; the averageS clause was rewritten that way.
- **`\valid_range`, `\round_error`, `ulp`, `\pow`, `\log` and axiomatic blocks** have no equivalent. Each port's header says what was dropped.

## `eps_line` with the exact claim (31 December)

`ensures #Real(result != 0 ==> result == l_sign(...) * l_sign(...))` says more than the clause from before, which only knew that the result is -1, 0 or 1. It takes 2 s
instead of 0.1 s, and when many other proofs run at the same time, 20 s weren't always enough.
