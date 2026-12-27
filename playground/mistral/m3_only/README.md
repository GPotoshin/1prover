# M3 — `-only:NAME` prints nothing about other procedures

Before: `-only:counting_sort` on the counting-sort folder printed all seven
procedures, and the file line said `7 proved`. The numbers and the list now
follow the choice: `1 proved`, one line, one entry in JSON.

What the chosen one relies on is still proved — silently. That is the point of
`-only`: a quick answer about one procedure, not a smaller proof.

## What changed

| File | Change |
| --- | --- |
| `results.odin` | `is_shown := is_chosen(theorem.name)`; `is_listed` follows it; every counter that ends up in the summary is only incremented for what is shown; a file with nothing shown prints no header. |
| `results.odin` | the chosen procedure is printed even without `-all`; `slowest one` is only recorded for it. |
| `jobs.odin` | `slowest check` is only recorded for a chosen theorem. |
| `report.odin` | `slowest check` is not printed under `-only`: its reason names the callee ("the call of emit_counts_out breaks ..."), which is about another procedure. |
| `packages.odin` | an `-only` name that doesn't exist now sets `statistics.broken`, so the run exits 1. Before it printed a message and exited 0. |

## How it is checked

```sh
ODIN_PROVER=/tmp/odin-prover-m3 sh playground/mistral/m3_only/check.sh
```

Thirteen checks, all passing:

- one name → exactly one line, `1 proved` in the file line and the summary;
- no helper name appears anywhere in the output;
- two names → both, `2 proved`;
- without `-all` the chosen one is still printed;
- JSON `theorems` is exactly `["counting_sort"]` and `summary` is `1 proved`;
- an unknown name exits 1 with the message on stderr;
- a chosen one that fails (`down_wrong`) is listed and the run exits 1;
- without `-only` all eleven are listed as before.

`try.sh test/control_flow` still gives 34 right and proved, 0 false.

## One note on the type audit — resolved

For a while `playground/type_audit/check.sh` failed on `conversions`, where nine
`_wrong` procedures were reported `wrong` instead of `not proved`. O-015 made
that distinction on purpose and updated the audit; it exits 0 again. See
`FRICTIONS.md`, K8.
