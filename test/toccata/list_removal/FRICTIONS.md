# list_removal

[list_removal](https://toccata.gitlabpages.inria.fr/toccata/gallery/list_removal.en.html). Taking one entry out of a linked list, once with the entry before it and once with a pointer to the link.

## How it is proved

The finite map `nodes` has the address of every entry and of nil at the end. The caller gives the length and the position of the entry. The ensures says what the list is afterwards, and that every other link is as before. Entries with equal values stay different.
