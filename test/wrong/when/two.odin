package wrong_branches

@(private="file") MODE :: 2
when MODE == 1 { TWO :: 10 } else when MODE == 2 { TWO :: 20 } else { TWO :: 30 }
when BASE == 5 { SHARED :: 3 } else { SHARED :: 4 }

// It depends on what another 'when' has chosen, further down.
when LATER > 6 { LAST :: 1 } else { LAST :: 0 }
when BASE == 5 { LATER :: 7 }

// @Verif ensures result == 10 + LAST
two_wrong :: proc() -> int { return TWO + 1 }
