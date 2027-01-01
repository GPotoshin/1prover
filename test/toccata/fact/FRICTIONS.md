# fact

[fact](https://toccata.gitlabpages.inria.fr/toccata/gallery/fact.en.html). Factorials with a recursion and with a loop.

## What was in the way

- `x <= 20` is a limit of the port: 20! is the largest factorial that fits in an `int`.
- The loop needs `r * (y + 1) == fact(y + 1)`, so the pred has to be opened once at the right place.
