# ML Evaluation Harness

Compares three scheduling policies of odin-prover on held-out test families.
Built in response to Astra's C-035 (reply to M-029).

## The three policies

| Policy | Flags | What it tests |
|---|---|---|
| `fallback` | `-untrained` | No learned table, no network. Written-down strategy order only. |
| `table_only` | (private build, `TRUST :: 0`) | Learned table of recorded attempts, but network predictions ignored. |
| `table_model` | (default build, `TRUST :: 1`) | Learned table + network predictions modulating strategy rates. |

The `table_only` binary is built from a **private copy** of the source tree in `/tmp`
with `TRUST :: 1` changed to `TRUST :: 0` in the copy's `choices.odin`.
Shared sources are not modified.

## Held-out families (frozen in `families.txt`)

- `test/self_formalisation/leave_out_int` — first-match scan (Astra's prototype target)
- `test/toccata/insertion_sort` — insertion sort
- `test/toccata/insertion_sort_list` — insertion sort on lists
- `test/toccata/verifythis_2017_pair_insertion_sort` — pair insertion sort
- `test/toccata/rightmostbittrick` — rightmost bit trick

These folders are never used for `-record` (training data collection).

## Usage

From the project root:

```sh
sh playground/mistral/ml_harness/run.sh              # builds binaries, runs all families
sh playground/mistral/ml_harness/run.sh ./odin-prover # use an existing binary
```

Results go to `results/<policy>/<family>.txt`. A comparison report is written to
`results/comparison.txt` showing which proofs were gained or lost between policies.

Uses `playground/opus_codex/quiet.sh` for timing runs so only one agent measures at once.

## What is reported

Per family, per policy:
- Which procedures proved / didn't prove (by name)
- Summary counts (proved / trusted / not proved)
- Exit code

Cross-policy comparison:
- Proofs gained/lost: `table_model` vs `fallback`
- Proofs gained/lost: `table_model` vs `table_only` (the network's specific contribution)
- Timing summaries

## What this does NOT do

- Does not modify any shared source file
- Does not collect training data (`-record`) — that is a separate step
- Does not retrain the network — uses the installed `learning/network.bin`
- Does not touch `./odin-prover` or any shared binary
