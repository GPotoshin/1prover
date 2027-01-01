# dfa_example

[dfa_example](https://toccata.gitlabpages.inria.fr/toccata/gallery/dfa_example.en.html). An automaton with two states that accepts the words ending with a 1. Two procedures call each other and read from a stream.

## What was in the way

- **A stream that is nil.** The runs try `s = nil`, and then `get` stops. `requires s != nil` can't be said about a pointer that is changed, because for the proof it is a variable of the caller and never nil. `requires s.state == s.state` says nothing and still keeps these runs out.
- **The ensures of `get` was too weak.** The four lemmas need to know that there was a letter: `ok ==> old(s.state) != nil && ...`. With that each state is proved from the ensures of the other one.
- **`decreases length(s.state)`** on both states is the variant of the original, with a pred for the length of a word.
- The theory of regular expressions isn't here. `in_r1` and `in_r2` say directly what the original proves about them: the word ends with a 1, or is empty.
