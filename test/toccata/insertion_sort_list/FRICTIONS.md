# What was in the way

Notes from porting [insertion_sort_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/insertion_sort_list.en.html): insertion into a sorted list, and the sort that uses it.

- odin-prover says `NOT PROVED in insert: maybe the return breaks 'ensures sorted_list(result)'`, with `of the pred 'sorted_list' this isn't proved: 'l.next == nil || l.value <= l.next.value', but the rest is`; `insertion_sort` then says `it relies on insert, and that isn't proved`.
- What it needs: that the head of `insert(x, r)` is not below the `l.value` in front of it. The original gets that from the clone of `list.Sorted`; here `sorted_list` unfolds one step, and `permut` is `count_in` per value, so nothing relates `insert(x, l)` to `l` element by element.
- A lemma stating that (`front(insert(x, l)) == l.value`, by induction on `l`) is refused from both ends: inside `insert` — `in its own clauses 'insert' can only be used with its parameters, as what it returns` — and outside it — `its clauses can't use 'insert', because that relies on 'keeps_front'`. The fact has to come from the shape of `sorted_list`, not from a lemma about `insert`.
