# What was in the way

Notes from porting `verifythis_2021_dll_to_bst`. `size` and `size_alt` are written; nothing is proved.

- **The nodes are `fmap.Fmap` from `loc` to `loc`** (`clone fmap.MapImp`), and `dll`/`tree` are recursive predicates over `seq loc` and `bintree.Tree`. Here `prev`/`next` are `[]int` of indices with `-1` for null, and there is no `tree int`, so only `dll` (a run of `i + 1`) is stated.
- **`prev` and `next` are both written, so `is_disjoint(prev, next)` is needed**: `changing a slice without 'requires is_disjoint(prev, next)', because they may overlap, isn't supported`, and `inorder` needs it against `out` as well.
- **`loc` is abstract with a `val eq`**, so `null` is `-1` in the code and `0 <= head && head < len(next)` replaces `valid prev next s`; `size` guards `head < 0` and `nxt < 0` before recursing.
- **The balance bound `power 2 (h - 1) <= n < power 2 h`** needs `height`/`size` of `bintree`; nothing about it is said here.
