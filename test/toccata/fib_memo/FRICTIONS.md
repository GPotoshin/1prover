# What was in the way

Notes from porting [fib_memo](https://toccata.gitlabpages.inria.fr/toccata/gallery/fib_memo.en.html): Fibonacci with a table of what is known already. @RESULT@

- **`map` in the code wasn't supported.** Now `m[k]`, `value, found := m[k]`, `m[k] = v`, `k in m`, `delete_key` and pointers to maps are. The keys have to be `int`, and a map can't be copied or be a part of something else, because then two names could mean the same one.
