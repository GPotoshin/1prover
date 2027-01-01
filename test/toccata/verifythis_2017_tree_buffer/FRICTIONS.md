# verifythis_2017_tree_buffer

[verifythis_2017_tree_buffer](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2017_tree_buffer.en.html). A buffer that remembers the last h elements, as a list that is only cut from time to time.

## What was in the way

- What the buffer stands for is a ghost field in the original, and a real field here.
- `take_l` and `join_l` are recursive preds. Two lemmas say that a beginning of the first list is a beginning of both, and that equal beginnings have equal shorter ones.
