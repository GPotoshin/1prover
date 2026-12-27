# What was in the way

Notes from porting `verifythis_2018_register_allocation`. `replace` and `init` are proved; the rest is not.

- **There is no set and no finite map in odin-prover**: `Dvar.t Svar.set` becomes one `[]bool` of `n * n` places and the domain another `[]bool`, so `Dvar.mem`/`Dvar.find`/`union`/`cardinal` are index arithmetic and the lemmas (`sym_merge`, `no_collision`, `MergeValue`) have nothing to unfold.
- **Two slices written together need `is_disjoint`**, else `changing a slice without 'requires is_disjoint(g, dom)', because they may overlap, isn't supported`; `rem`, `merge`, `all_from`, `available` and `irc` now say it.
- **`out[a[k]]` needs the range of `a` as a requires**: without `forall k in 0..<len(s) :: 0 <= a[k] && a[k] < n` odin-prover stops with `Bounds check failed: 1 is out of range 0..<1`; the same for `n <= len(out)`.
- **`irc` recurses on `Dvar.size g`** with `pick` and `coalesce`, which need a map to pick from; the colouring here walks the domain in order and only the bound on each register is stated.
