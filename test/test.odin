package test

/* @Verif
ensures result >= a && result >= b
ensures result == a || result == b
*/
max :: proc (a: int, b: int) -> int {
    if a > b {
        return a
    } else {
        return b
    }
}

