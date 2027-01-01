# linked_list_rev

[linked_list_rev](https://toccata.gitlabpages.inria.fr/toccata/gallery/linked_list_rev.en.html). Reversing a linked list in place, and appending to one.

## How it is proved

The caller gives a finite list of the locations with a cut between the two chains. `app` proves their order and that one link has changed. The reversal proves every reversed link, and that all other cells are as before.

## What was in the way

- The links are the array `next`, as the original has them in a map from locations to locations.
- **Joining a chain with itself** makes a circle, and the first contract of `app` allowed that.
