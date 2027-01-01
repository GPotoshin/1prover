# bitwalker

[bitwalker](https://toccata.gitlabpages.inria.fr/toccata/gallery/bitwalker.en.html). Reading and writing fields of bits in a stream of bytes.

## Still open

- `poke_8bit_array` is not proved: maybe the return breaks 'ensures forall i in 0..<8 * len(addr) :: i != pos ==> nth8_stream(addr, i) == old(nth8_stream(addr, i))'
- `peek` is not proved: search budget exhausted
- `poke` is not proved: without poke_8bit_array
- `peekthenpoke` is not proved: maybe the return breaks 'ensures peek(start, width, addr) == peek(start, width, old(addr))'
- `pokethenpeek` is not proved: maybe the return breaks 'ensures (width == 64 || value >> uint(width) == 0) ==> result == value'

## What was in the way

- **What is proved** is about one bit at a time: `peek_64bit`, `poke_64bit`, `peek_8bit` and `poke_8bit`. A store tells bits in other bytes from other bits in the same byte.
- **What is open** is the step from one bit to a field of up to 64. The loops handle every bit correctly, but the order of the bits in the stream is the opposite of the one in the word, and the sum over all rounds isn't found. Why3 has the theory `nth` and `eq_sub` of its library for that.
- `peekthenpoke` and `pokethenpeek` also call `poke` with a `width` that is only known to be at most 64, and it wants less than that.
