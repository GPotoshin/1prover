package test

/* @Verif
ensures max(a, b) == a
*/
max :: proc (a: int, b: int) -> int {
    if a > b {
        return a
    } else {
        return b
    }
}

