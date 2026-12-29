# Recheck on 29 December 2026

Both removals and `first` prove. The finite `nodes` map records every address, including the nil sentinel. The caller supplies the length and position of the victim. The postcondition describes the surviving sequence and frames every link other than the predecessor's. Equal payloads do not collapse distinct nodes.

# What was in the way

[list_removal](https://toccata.gitlabpages.inria.fr/toccata/gallery/list_removal.en.html): removing one entry from a singly-linked list, twice.

- Both procedures: `NOT VERIFIED in remove1: assigning to 'next' of something other than a local struct isn't supported` (and the same for `remove2`). The original writes the list with `set prev (get curr)`; here the link to change is reached through a local pointer (`prev := head`), and a field written through a local pointer is refused. Through a parameter pointer it is supported — `p.next = q` for `p: ^Node` proves — but not through a local, and not in a chain (`p.next.next = q`).
- What it needs: a store fact against `old(p.next)` the way slices already get `is_permutation`/`count_equal`, so that `contains` and `length` survive the change, and the same for a pointer held in a local. `first` (reading a field) is proved.
