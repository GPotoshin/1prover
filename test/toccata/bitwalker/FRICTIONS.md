# What was in the way

## Verification on 30 December 2026

7 of 10 declarations proved. `peek` is not proved. `peekthenpoke` is not proved. `pokethenpeek` is not proved.

The byte update now distinguishes positions in other bytes from other bits in the same byte. The remaining stream proofs also need the relationship between the stream ordering and the bits of the returned word.

## Earlier notes from the port

Notes from porting [bitwalker](https://toccata.gitlabpages.inria.fr/toccata/gallery/bitwalker.en.html): reading and writing bit fields in a stream of bytes. Six of the ten procedures are proved; the four that move multi-bit fields are not.

- `poke_64bit`, `peek_64bit`, `peek_8bit`, `poke_8bit`, `peek_8bit_array`, `poke_8bit_array` are all **proved**.
- `NOT PROVED in peek`: the return does not break `ensures start + width <= 8 * len(addr) ==> forall i in 0..<width :: bit(result, uint(i)) == nth8_stream(addr, start + width - i - 1)`. The loop invariant connects `retval` to the stream bits, but the proof cannot close the final step from the loop exit to the postcondition. Why3 uses the bitvector library's `nth` and `eq_sub` for this.
- `NOT PROVED in poke`: the return does not break `ensures result == 0 ==> forall i in start..<start + width :: nth8_stream(addr, i) == bit(value, uint(width - i - 1 + start))`. Same gap: the loop writes each bit correctly but the proof cannot assemble the whole range.
- `NOT PROVED in peekthenpoke` and `pokethenpeek`: the call of `poke` breaks its `requires width < 64`. The caller only knows `width <= 64` from its own requires; the strict `<` is not derived.
- What it would need: a bitvector theory with `nth`/`eq_sub` over streams, or a set of lemmas connecting `poke_64bit`/`peek_64bit` at the word level to `nth8_stream` at the stream level.
