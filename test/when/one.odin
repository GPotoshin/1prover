package branches

// Both files have a private MODE, and each 'when' has to go by the one of its own file.
@(private="file") MODE :: 1
when MODE == 1 { ONE :: 10 } else { ONE :: 20 }

// @Verif ensures result == 10 + SHARED
one :: proc() -> int { return ONE + SHARED }
