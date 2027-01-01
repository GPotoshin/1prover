# binary_multiplication

[binary_multiplication](https://toccata.gitlabpages.inria.fr/toccata/gallery/binary_multiplication.en.html), the version for machine numbers of any sign,
with three invariants.

## What was in the way

- **`for y != 0 { ... y /= 2 }`** was only proved "if it terminates". Now it's tried whether `abs(y)` gets smaller.
- **`a * b == Zahl(a) * b` says nothing**, because one `Zahl` makes both sides exact. I wanted to say that nothing overflows. That is `min(int) < Zahl(a) * b && Zahl(a) * b <= max(int)`.
- The result is right even if it overflows, because all of that is done modulo 2^64. 1prover can't prove that yet.
