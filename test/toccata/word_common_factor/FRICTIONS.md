# What was in the way

Notes from porting [word_common_factor](https://toccata.gitlabpages.inria.fr/toccata/gallery/word_common_factor.en.html): two words that commute are powers of the same one. 2 proved in 1 s with one `use`. 10 of 12 planted mistakes are noticed; the others only take another power of the empty word.

- **It wasn't known that it terminates,** because the arguments change places: `common_factor(b, a)`. Now the lengths are tried in lexicographic order too, for slices and strings.
