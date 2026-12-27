# What was in the way

[sieve](https://toccata.gitlabpages.inria.fr/toccata/gallery/sieve.en.html): every number starts marked, each prime strikes out its multiples from i*i on.
- `incr` is proved; the sieve is not: `NOT PROVED in sieve: maybe 'invariant forall j in 2..<i :: t[j] ==> is_prime(j)' isn't kept by an iteration` (32638 runs of the code don't break it) and `maybe the return breaks 'ensures forall i in 2..<n :: is_prime(i) ==> result[i]'`.
- The inner loop keeps `i * i <= s` and `(s - i * i) % i == 0`, the ghost `r` of the original (`s = r * i`); what is missing is that a struck number is composite and that an earlier round struck every number below i*i with a factor below i. The original states both as `[@expl:thm]` asserts over `k * l`; kept as an invariant, `no_factor_lt bnd num` (a `forall` over two ranges) took 186 s of work and proved nothing, so it is only defined here.
- What it needs: `prime` as a built-in or the number theory of `int.Prime`, and lemmas about `x % k`. The folder costs about half a minute of proof search.
