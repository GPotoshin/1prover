# dyck

[dyck](https://toccata.gitlabpages.inria.fr/toccata/gallery/dyck.en.html). Does a word of parentheses fit together? 5 of 5 planted mistakes are noticed.

## What was in the way

- **"There is an r between them"** is what a Dyck word is, and an `exists` in a recursive pred gave no proof. Dyck words are a recursive set now.
- **"The assert can be wrong, if  can return this"** had no name in it: the trusted procedure was the one that calls itself.
- **`-audit:mutations` said that a mistake in `is_end` isn't noticed.** The clauses use that procedure, so they changed with it. Such a procedure isn't tried any more.
