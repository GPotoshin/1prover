# What was in the way

## 27 December 2026 · Both procedures proved

The low mask and logical right shift express zero bits below and above the chosen position.
The postconditions still tie that position to both the input and the isolated bit. The executable
examples cover all 64 single-bit positions and inputs with higher bits set.

## Initial failure

Notes from porting [rightmostbittrick](https://toccata.gitlabpages.inria.fr/toccata/gallery/rightmostbittrick.en.html): the trick `x & -x` isolates the lowest set bit of a 64-bit word. The code and the clauses are here; the proof is not.

- odin-prover says `NOT PROVED in rightmost_position_set: maybe the return breaks 'ensures result < 64'` and `ensures bit(a, result)`. The loop invariant `zeros_below(a, i)` is not kept by an iteration: when the loop exits because `a >> i & 1 == 1`, the proof does not know that bit `i` is set, only that the loop condition failed.
- `NOT PROVED in rightmost_bit_trick: maybe the return breaks 'ensures bit(result, p)'`. The connection between `x & (~x + 1)` and the position `p` returned by `rightmost_position_set` is the heart of the trick; Why3 proves it with the bitvector library (`nth`, `eq_sub`), which odin-prover has no encoding for. The cheaper ensures (`result != 0`, `result & (result - 1) == 0`, `result <= x`) are stated but the link to `p` is what is missing.
- What it would need: a lemma that `x & -x` has its lowest set bit at the same position as `x`, which is a bitvector identity odin-prover cannot yet express over `u64` with a symbolic shift index.
