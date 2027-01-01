# arm

[arm](https://toccata.gitlabpages.inria.fr/toccata/gallery/arm.en.html). An insertion sort with a sentinel that counts the rounds of its loops, a small machine with memory and registers, and two paths of the proof about its assembly code.

## What was in the way

- **What a store leaves alone** is said as `forall k: int :: k != a ==> mem^[k] == old(mem^[k])`. A whole map with one change, `old(mem^)[a := v]`, can't be written for a map behind a pointer. With it `path_init_l2` shows that writing `i` on the stack doesn't touch the data, and that is what `separation` is for.
- **`requires nil != mem`** is there for `ldr`, because reading through a nil pointer stops the program.
- The two counters are ghosts in the original. Here they are results, so that `examples.odin` can check them as well. The original says only something about the counters, and nothing about the order, so neither does the port.
- **`assume { !le = False }` became `ensure(le == false)`.** The result says "if no ensure stops it". In Odin it would stop the program, so the example only calls it with `i = 11`, where it doesn't.
