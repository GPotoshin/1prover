# overview

`test/places`, `test/maps`, `test/dynamic_arrays`, `test/when` and this folder hold what works since 31 December 2026, and `test/wrong/places`,
`test/wrong/overview` and `test/wrong/when` the false claims that belong to it. Everything in these folders is proved. This is what isn't in them:

- **A loop over a dynamic array that gets longer in the body** is refused. Odin asks for the length in every round. `for i := 0; i < len(a); i += 1` says
  the same and works.
- **A loop over a map** goes through the keys in an unknown order. That each key has its turn is known, but no invariant can say which ones already had
  theirs. So "the sum of all values" can't be said, only what holds for every key.
- **`for k, &v in m`** needs an invariant about `m[k]`. Nothing is guessed there.
- **A counterexample needs a program that Odin can compile**, and that is made from the file of the procedure. If it uses what a `when` in another file
  declares, the answer is *not proved* and not *wrong*.
- **The condition of a `when` in a file** can be made of numbers, strings, enums, `size_of`, `ODIN_OS` and other constants, but not of a field of a
  constant struct.
- **`a, b = b, a` with two slices** and comparing two pointers are refused, because then two names would change places.
