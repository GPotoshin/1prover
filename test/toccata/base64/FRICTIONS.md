# What was in the way

Notes from porting [string_base64_encoding](https://toccata.gitlabpages.inria.fr/toccata/gallery/string_base64_encoding.en.html). 8 proved in 3 s: decoding gives back what was
encoded, there is only one encoding, and every encoding is valid. No invariant, no assert, and no lemma has a body. It gives the same as `core:encoding/base64`.

- **`case 'A'..='Z'`** wasn't supported in a `switch`, and a `u8` couldn't be an index. Both work now.
- **`DIGITS[n]`** with a constant text was 64 equations for Z3. Now it is what a person would write: `n + 65` below 26, and so on.
- **A counterexample that wasn't one:** `s = "", r = ""` for `s == r`. Two strings with the same bytes are equal, and odin-prover didn't know that. It also didn't know that a byte is in `0..=255`.
- **`c - 'A'` in a clause** wrapped like a `u8`, though it was compared with an `int`. Now that is exact.
- **Facts about every third element** (`t[4 * i]` for `s[3 * i]`) needed a helping assert. Now odin-prover tries the group that an element is in.
