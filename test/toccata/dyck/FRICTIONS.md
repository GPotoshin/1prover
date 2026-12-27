# What was in the way

Notes from porting [dyck](https://toccata.gitlabpages.inria.fr/toccata/gallery/dyck.en.html): does a word of parentheses fit together? 4 proved in 0.1 s. 5 of 5 planted mistakes are noticed.

- **"There is an r between them"** is what a Dyck word is, and an `exists` in a recursive pred gave no proof. Dyck words are a recursive set now.
- **"The assert can be wrong, if  can return this"** had no name in it: the trusted procedure was the one that calls itself.
- **`-mutate` said that a mistake in `is_end` isn't noticed.** The clauses use that procedure, so they changed with it. Such a procedure isn't tried any more.
