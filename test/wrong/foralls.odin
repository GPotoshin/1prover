package wrong

// What a forall says first is used to simplify the rest of it, and a value that is only there because it is equal to something is replaced by
// that. If one of them went too far then something in here would be proved.

// @Verif ensures forall v: int :: (exists i in 0..<len(a) :: a[i] == v) ==> v > 0
elements_wrong :: proc(a: []int) {}

// @Verif requires forall i in 0..<len(a) :: a[i] > 0
// @Verif ensures forall v: int :: (exists i in 0..<len(a) :: a[i] == v) ==> v > 0
elements :: proc(a: []int) {}

// @Verif ensures forall v: int :: (exists i in 0..<len(a), j in 0..<len(a) :: i != j && a[i] == v && a[j] == v) ==> v == 0
twice_wrong :: proc(a: []int) {}

// @Verif requires forall i in 0..<len(a), j in 0..<len(a) :: i != j ==> a[i] != a[j] || a[i] == 0
// @Verif ensures forall v: int :: (exists i in 0..<len(a), j in 0..<len(a) :: i != j && a[i] == v && a[j] == v) ==> v == 0
// The name is 'twice_only' and not 'twice': wrong.odin has a pred called twice, and a pred and a procedure with one
// name is an ambiguity in every clause that mentions it, which 1prover now refuses.
twice_only :: proc(a: []int) {}

// @Verif ensures forall v: int :: (exists i in 0..<len(a), j in 0..<len(b) :: a[i] == v && b[j] == v + 1) ==> v < 0
neighbours_wrong :: proc(a, b: []int) {}

// @Verif ensures forall v: int :: (exists i in 0..<len(a) :: a[i] == v) || v < 0
all_values_wrong :: proc(a: []int) {}

// @Verif ensures forall v: int :: !(exists i in 0..<len(a) :: a[i] == v && v > 5)
large_value_wrong :: proc(a: []int) {}

// @Verif ensures forall i in 0..=len(a) :: (0 if i < len(a) else 1) == 0
last_place_wrong :: proc(a: []int) {}

// @Verif ensures forall i in 0..<len(a) :: (0 if i < len(a) else 1) == 0
last_place :: proc(a: []int) {}

// @Verif ensures forall i in 0..<len(a) :: (1 if i < len(a) - 1 else 0) == 1
before_last_wrong :: proc(a: []int) {}

// @Verif ensures forall i in -1..<len(a) :: (0 if i >= 0 else 1) == 0
from_below_wrong :: proc(a: []int) {}

// @Verif ensures forall i in 0..<len(a) :: forall j in i..<len(a) :: (0 if j > i else 1) == 0
inside_wrong :: proc(a: []int) {}

// @Verif ensures forall i in 0..<len(a) :: forall j in i..<len(a) :: (0 if j >= i else 1) == 0
inside :: proc(a: []int) {}

// @Verif ensures forall i in 0..<len(a), j in 0..<len(a) :: i <= j ==> (0 if i < j else 1) == 0
in_same_place_wrong :: proc(a: []int) {}

// @Verif ensures forall i in 0..<len(a), j: int :: (0 if j < len(a) else 1) == 0
unlimited_wrong :: proc(a: []int) {}

// @Verif ensures forall i: int :: i < n ==> (0 if i < n + 1 else 1) == 0
largest_wrong :: proc(n: int) {} // for max(int)

// @Verif requires n < max(int)
// @Verif ensures forall i: int :: i < n ==> (0 if i < n + 1 else 1) == 0
one_more :: proc(n: int) {}

// @Verif ensures forall i: int :: i < n + 1 ==> (0 if i < n else 1) == 0
one_more_wrong :: proc(n: int) {}

// @Verif ensures forall i: int :: i < n || (0 if i < n else 1) == 0
other_side_wrong :: proc(n: int) {}

// @Verif ensures forall i: int :: i < n || (1 if i < n else 0) == 0
other_side :: proc(n: int) {}

// @Verif ensures exists i in 0..<len(a) :: (0 if i < len(a) else 1) == 0
somewhere_wrong :: proc(a: []int) {}

// @Verif requires len(a) > 0
// @Verif ensures exists i in 0..=len(a) :: (0 if i < len(a) else 1) == 1
somewhere :: proc(a: []int) {}

// @Verif ensures forall i in 0..<len(a) :: (a[i] if a[i] > 0 else -a[i]) > 0
size_wrong :: proc(a: []int) {}
