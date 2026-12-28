# What was in the way

Notes from porting [binary_multiplication](https://toccata.gitlabpages.inria.fr/toccata/gallery/binary_multiplication.en.html), the version for machine numbers of any sign.
1 proved in 0.4 s, with three invariants.

- **`for y != 0 { ... y /= 2 }`** was only proved "if it terminates". Now it's tried whether `abs(y)` gets smaller.
- **`a * b == Zahl(a) * b` says nothing**, because one `Zahl` makes both sides exact. I wanted to say that nothing overflows. That is `min(int) < Zahl(a) * b && Zahl(a) * b <= max(int)`.
- The result is right even if it overflows, because all of that is done modulo 2^64. odin-prover can't prove that yet.

## Search with a 5,000 ms budget on 28 December

In `multiply`, each iteration must preserve
`z + Zahl(x) * y == Zahl(a) * b`. The search left the update that transfers
part of the product into the accumulator open.
