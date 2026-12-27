# What was in the way

Notes from porting [foveoos11_challenge3](https://toccata.gitlabpages.inria.fr/toccata/gallery/foveoos11_challenge3.en.html): find two different numbers that are both twice in a slice. @RESULT@

- **Three invariants are left.** They say "nothing before `i` is there twice, except for the one that was found", for two loops that share the work. `-hints` says that every one of them is needed.
