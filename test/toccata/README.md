# The Why3 gallery in Odin

Ports from the [Toccata gallery](https://toccata.gitlabpages.inria.fr/toccata/gallery/why3.en.html), one folder for each entry. A few entries of other authors are next to them, and Sterbenz and
Triangle are in [boldo](../boldo/README.md).

- `<name>.odin` is the port: the code, and the clauses of the original above it.
- `examples.odin` has a `main` that calls it with small inputs and checks the results with `assert`. It also checks what no clause says. `disamb` and `f_puzzle` have none, because there is nothing to call.
- `FRICTIONS.md` says what was in the way when it was ported, what 1prover had to learn for it, and where the port differs from the original. What isn't proved is under "Still open". That part is
  written by `test/verdicts.py --accept`, and nobody has to keep it up to date.

```sh
./1prover test/toccata/gcd -all
odin run test/toccata/gcd -out:/tmp/gcd
```

[STATUS.md](../STATUS.md) has the verdict of every proposition. How to port another one is in [PORTING_PLAYBOOK.md](../../HISTORY/PORTING_PLAYBOOK.md).

## What isn't here

| Entry | Why |
|---|---|
| `hoare_logic_and_games` | its source wasn't found anywhere: not in the repository of Why3, and its page didn't answer |
| `prover`, `DBchecker`, `colis_interpreter`, `symbolic_imp` | descriptions of larger developments in Why3 and Coq. Parts of three of them are in `prover`, `colis` and `symbolic` |
| `log_sum_exp_computations`, `fpexplog`, `fptrigonometry` | C programs with floats and proofs in Coq |
| `array_max_c`, `tree_max_c` | the same as `array_max` and `tree_max`, in C |

The sources are at `https://raw.githubusercontent.com/AdaCore/why3/master/examples/<name>.mlw`. Entries with several files have a folder there. Ten of them, whose ports were made from another
mirror, are kept in [why3-sources](why3-sources).
