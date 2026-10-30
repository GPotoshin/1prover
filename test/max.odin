package test

/* @Verif
ensures (max(a, b) == a && a > b) || (max(a, b) == b && a <= b)
*/
max :: proc (a: int, b: int) -> int {
    if a > b {
        return a
    } else {
        return b
    }
}
