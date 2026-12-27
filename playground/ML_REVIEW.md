# Where learning can help odin-prover

26 December 2026 · [Coordination with Opus](opus_codex/README.md)

**Keep the installed weights.** The revised scheduler table retains all recorded attempts on the archived corpus. The change in replay time is small. A separate problem remains in invariant evaluation, where the omitted clause can influence the candidate pool.

I trained strategy models in a private copy and left the shared checkpoint unchanged. [The live benchmark](type_audit/README.md) predates the scheduler changes. After the changes I reran Toccata base64 and Why3 bbsort_permut with the installed checkpoint, two jobs and a fresh home. All eight base64 procedures and bubble_sort proved.

## What learning controls

The [queue](../queue.odin#L162) tries a batched first strategy with a 60 ms allowance per check. After a miss, [add_others](../attempts.odin#L169) builds alternatives. For attempts that can pause, [rates_of](../choices.odin#L77) combines recorded wins and costs with predictions for three deadlines. The queue also rewards prior success on the same theorem.

Separately, [find_ideas](../ideas.odin#L514) filters loop invariants with concrete runs. [best_ideas](../ideas.odin#L681) normally admits 24 per loop, up to three from a family, with a special rule for equations. odin-prover checks the resulting candidates before relying on them. Keep that boundary. Learned scores can influence **which proofs finish** because the queue drops low rates and the idea list is capped. This matters even if every accepted proof is checked.

## 1. Preserve the outcome of each attempt

The old table used the first attempt for each strategy kind. [Training](../choices.odin#L410) and replay already included all attempts. In the archived rec3 corpus, 180 attempts repeated a kind within one check. For five checks this discarded every win.

[Table construction](../choices.odin#L461) now puts the second try of each kind in a second row, and so on. Every try keeps its cost, sign and theorem weight. 328 checks fit into 423 of 512 rows, retaining 2,741 of 2,741 attempts and 815 of 815 wins. An extra row can legitimately contain only failures. If a check cannot fit, the table skips that entire check and reports it. The model still learns from all checks with a recorded proof. The row number within a check tracks attempt order. It does not identify a seed or guarantee that two strategies used corresponding variants.

[Failure updates](../choices.odin#L68) now discount each contradicted win once per kind. If the recorded win took 10 ms and the queue pauses at 15, 30 and 60 ms, its weight becomes 0.02 of the original. Previously it fell to 0.000008. Notifications out of order cannot count it again.

### Five held-out directory folds

The experiment used the same outputs from three networks for all four policies in each fold. Strategy training used two threads and 25 rounds. Invariant training was skipped. Each cell is the sum of simulated seconds for the 328 checks with an available proof. Lower is better at equal coverage. The time includes the process cost in the replay code.

| Table | Failure discount | Table alone | With network at power 1 |
| --- | --- | ---: | ---: |
| First tries | Every pause | 179.123 | 175.420 |
| First tries | Once | 178.931 | 174.484 |
| All tries | Every pause | 179.644 | 175.302 |
| All tries | Once | 180.166 | 174.937 |

The combined change saved 0.483 simulated seconds with the network and cost 1.043 seconds without it. Neither difference justifies a speed claim. The first-try table loses observations even when its replay happens to finish sooner. The archived records predate the induction changes. Collect fresh records before deciding whether to replace the weights.

### What the other 14 checks cost

The [strategy-only replay](opus_codex/results/2026-12-26_strategy_replay.txt) found every recorded proof at all four network powers. At the current power of one, the 14 checks without a recorded win consumed 71.7 of 246.6 simulated seconds, about 29%. Changing the ranking alone left their total unchanged. The replay exhausts available attempts on those checks. A recording only covers one second per attempt. It cannot say whether a longer search would succeed.

Before tuning the model, measure how much of that cost the live queue actually incurs. Record where a counterexample ends the search, where the queue gives up and where a later proof succeeds. Replaying shorter budgets should count lost proofs alongside time saved. The live queue has parallelism and different stop rules. Do not infer a 29% live saving.

Training now honors an explicit `-jobs:2`. The default worker count is unchanged. The strategy-only experiment used an isolated build with idea training and checkpoint saving disabled. Normal `-train` still trains both models and writes the weights.

### Installed checkpoint before retraining

I read [network.bin](../learning/network.bin) as little-endian half precision using the current layout. Its SHA-256 starts with `dd1f29cf49b02072`. Six networks of 26,808 parameters and 96 base rates precede the 512 × 32 case table, then 512 weights and 128 average entries. The file measures 355,936 bytes, consistent with this layout.

| Observation | Value |
| --- | ---: |
| Rows with positive weight | 328 |
| Rows with exactly one winning kind | 137 |
| Positive-weight rows with no winning kind | 5 |
| Zero-based indices of those five rows | 12, 135, 196, 224, 313 |

The checkpoint contains no raw tries. The old loader still reads it. Only retraining and rebuilding can put the additional rows into a live executable.

## 2. Measure invariant discovery with the target truly absent

[record_ideas](../choices.odin#L321) calls `find_ideas` once with all written invariants present. [Candidate generation](../ideas.odin#L319) uses these as templates. The omitted clause is hidden from the context tokens later, and the written answer is inserted as a positive even if the generator could never produce it. The current score measures ranking given an answer. It cannot tell us whether odin-prover would discover that answer unaided.

For a small held-out set, disable one conjunct before generating candidates. Keep the answer separately for scoring. Record three numbers per loop.

1. Did the generator produce the omitted clause after canonicalization?
2. Did it survive filtering and selection with the real family caps and equation rule?
3. Did the theorem prove within budget, including cases where a different invariant worked?

Compare against the actual fallback. [Runtime](../ideas.odin#L590) ranks by text length, while [evaluation](../choices.odin#L512) counts tokens and ranks before diversity selection. The report now shares credit across ties. Two candidates tied for first each get half credit at rank one. This measures expected performance under random tie breaking. Replaying production selection remains a separate experiment.

### Which guesses helped a proof?

Keep written clauses as a separate source of supervision. For learned labels, record how [needed_candidates](../solver.odin#L71) reached each guess before [facts_of](../knowledge.odin#L57) saves a single boolean.

| Evidence | How to use it |
| --- | --- |
| A successful replay names the guess in its proof core | Sample as a possible positive. Keep track of dependencies on other guesses. |
| A replay fails and the guess's guard occurs in the path | Mark unknown. The fallback keeps every active guard it finds there. |
| A second search finds another true guess after the original proof | Leave it unlabelled. The original proof never tested its usefulness. |

For example, if the path contains guards A and B and replay times out, both can be marked needed even if A alone suffices. If B depends on C, the same uncertainty reaches C. Preserve that uncertainty along the dependency chain. A separate successful chain can still supply evidence for C.

Check a sample by withholding one guess through the entire run, including regeneration. Reprove the full file with a fresh home, `-no-cache` and `-jobs:2`. Record whether a different guess rescued the proof. A timeout only shows that the proof missed its budget. Keep this experiment separate from the verifier's decision to accept a proof.

## 3. Make the model and corpus identifiable

- The [Makefile](../Makefile#L1) now includes `learning/*` in the default target prerequisites. Expose the embedded model ID and fallback reason in diagnostic output so users can check an existing executable.
- [load_network](../choices.odin#L267) checks size only. Reordering strategies or tokens can preserve size while changing semantics. Version the checkpoint and records with the token mapping, attempt mapping, time limits and solver version. Refuse incompatible records and fall back explicitly for incompatible weights.
- [record_choices](../choices.odin#L287) skips an existing file keyed by directory and theorem key. A changed body or contract can retain that key. Use a fresh directory per run with `-no-cache`, then add a source and contract fingerprint to support safe resumption. Count skipped, failed and decoded records. [read_records](../choices.odin#L368) currently drops decode failures silently.

## 4. Decide if the model earns its cost

Keep the directory split, group near-duplicate exercises together and freeze one evaluation set before tuning. Run the same builds, job counts, seeds and time budgets. Compare three policies independently for scheduling and invariant selection.

| Policy | What it measures |
| --- | --- |
| Existing `-untrained` | Fallback scheduling and short-text ranking |
| Table alone | Benefit of measured costs and failure updates with neural multiplier set to one |
| Table plus model | Additional value of formula-specific predictions |

The second policy exists as trust zero in replay. It needs a separate live switch. [time_until_proof](../choices.odin#L576) simulates one check to 1,000 ms, while the live queue has parallel jobs, thresholds, restarts and a 3,000 ms tail. The report now separates replay misses from the time spent on checks without any recorded win. Keep that distinction in a live comparison.

Track newly proved and lost theorems by name, time to a confirmed counterexample, median and p95 wall time, total CPU and time spent scoring. Include cold and cached runs separately. If the table matches model coverage at lower cost, use it for strategy scheduling and keep investigating learning for invariants. If generation misses most useful clauses, work on templates before changing the transformer.

## Training cost

[train](../learning/training.odin#L46) creates and destroys workers and allocates two traces per worker on each batch of 32. Profile this before changing it. If startup dominates, reuse workers and traces for a training run, keeping gradients private until the batch barrier.
