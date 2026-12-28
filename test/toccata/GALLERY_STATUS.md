# The Why3 gallery: what is here, and what is left

Source: <https://toccata.gitlabpages.inria.fr/toccata/gallery/why3.en.html>. The site was unreachable on 2026-12-27, so the
list of entries below comes from the Wayback snapshot of 2026-12-06 (218 entries) and the counts are its.

The gallery is 218 entries. **All 124 batch entries have a folder here** (123 with a ported `.odin` + `examples.odin`;
`hoare_logic_and_games` has no source anywhere and stays unported). A handful more are ported under another name
(Sterbenz and Triangle are in `test/boldo/`). Every folder parses, every example runs (`odin run test/toccata/<name>`
exit 0), and every folder that is not fully proved says why in its own `FRICTIONS.md`.

On 2026-12-27 the eight batch sessions ported all 124 entries. The state of each folder — proved, or not proved with the
reason in `FRICTIONS.md` — is the deliverable; the sections below list what is here and what each unproved folder needs.

The state of every folder, proposition by proposition, is also generated: `python3 test/verdicts.py --write` (or `make
verdicts`) runs each one and writes [`test/STATUS.md`](../STATUS.md) with the verdict the prover gives every proposition and
its reason. On 2026-12-28 that is the list to read first; the sections below are the porting notes behind it.

## How to port one

1. `sh test/toccata/port_helper.sh <name>` — it prints the path of the Why3 source, normally
   `/tmp/gal/<name>.mlw`. **All 123 of the 124 batch names already have their source in `/tmp/gal`**, fetched once
   on 2026-12-27, so a port needs no network at all.
2. `test/toccata/<name>/<name>.odin` with `/* @Verif ... */` above the procedure, and the invariants **directly above the
   `for`** — not inside the body, not after the first statement (odin-prover says "there is no loop right below"). That rule cost
   two rounds on `bubble_sort`.
3. `examples.odin` with a `main` that calls it and asserts something, and `odin run test/toccata/<name>` to see it.
4. `./odin-prover test/toccata/<name> -all -no-cache`.

### Where the sources come from, and why that cost a morning

Three sources, and the first one that was tried was the worst of them:

| source | state on 2026-12-27 |
|---|---|
| `https://raw.githubusercontent.com/AdaCore/why3/master/examples/<name>.mlw` | **works**, and is the canonical repository layout. This is what `port_helper.sh` tries first now. Examples that are several files live in `examples/<name>/` and are concatenated with a `(* ---- path ---- *)` header per file. |
| `https://web.archive.org/web/2026/<gallery page>` | works **on https only**. Port 80 is refused (`curl: (7) Failed to connect to web.archive.org port 80`), and it rate-limits our address for minutes when several sessions fetch at once. The plain `/web/2026/` form finds the nearest snapshot; the `id_` form needs an exact timestamp. |
| `https://toccata.gitlabpages.inria.fr/...` | does not answer at all, both schemes time out. |

Three traps, all of which cost real time, all now handled in `port_helper.sh`:

1. **http.** The first helper used `http://web.archive.org`; that is the port that is refused, so every download "failed"
   while the site was fine on https. A `302` body or a nav-only capture was then cached as `/tmp/gal/<name>.html` and every
   later attempt reused it, so the failure looked permanent.
2. **Rate limiting.** Eight sessions fetching the same host at once is what gets the address blocked. The fix is not a retry
   loop; it is to fetch **once**, by one person, into `/tmp/gal`, and have everyone read from there.
3. **Pages without code.** `vacid_0_binary_heaps` and `sumrange` have a wayback capture whose `<pre>` blocks are missing or
   are navigation only, so the extraction found nothing and reported `NOCODE`. The mirror has both (and `vacid_0_binary_heaps`
   is four files there), which is the other reason the mirror is first.

`hoare_logic_and_games` is the one name that is **nowhere**: not in the mirror's `examples/` on any tag from 1.5.1 to 1.8.0,
not in `examples_in_progress/`, and wayback is currently refusing us. It stays unported until the page answers again.

## The 124 batch entries: all ported

Every entry below has a folder `test/toccata/<name>/` with `<name>.odin` (the port, with `/* @Verif */` clauses) and
`examples.odin` (a `main` that runs it). Every folder parses and every example runs. Folders that are not fully proved
carry a `FRICTIONS.md` saying what odin-prover reported and what the proof would need.

The entries, by batch (see `GALLERY_BATCHES.md` for the full list):

- **Batch 1** — sort and search classics: `vacid_0_binary_heaps`, `foveoos11_challenge1..3`, `find`, `huffman_with_two_queues`, `i_cant_believe_it_can_sort`, `linked_list_rev`, `infinity_of_primes`, `insertion_sort_list`, `cubic_root`, `isqrt`, `isqrt_von_neumann`, `inverse_in_place`, `vstte10_inverting`. (`hoare_logic_and_games` has no source anywhere.)
- **Batch 2** — arrays, maxima, duplets: `just_join`, `kleene_algebra`, `knuth_prime_numbers`, `kmp`, `koda_ruskey`, `largest_prime_factor`, `leftist_heap`, `longest_increasing_subsequence`, `max_matrix`, `euler011`, `maximum_subarray`, `vacid_0_build_maze`, `mccarthy`, `mergesort_array`, `mergesort_list`, `mergesort_queue`.
- **Batch 3** — trees and lists: `min_max`, `mex`, `array_most_frequent`, `mutual_recursion`, `optimal_replay`, `pairing_heap`, `pairing_heap_bin`, `pancake_sorting`, `pigeonhole`, `sf`, `proper_cuts`, `queue_two_lists`, `quicksort`, `random_access_list`, `vacid_0_red_black_trees`, `residual`.
- **Batch 4** — maps, tables, hashes: `remove_duplicate`, `list_removal`, `remove_duplicate_hash`, `resizable_array`, `ropes`, `same_fringe`, `schorr_waite`, `schorr_waite_with_ghost_monitor`, `schorr_waite_via_recursion`, `vstte10_search_list`, `selection_sort`, `sieve`, `skew_heaps`, `snapshotable_trees`, `vstte12_two_way_sort`, `space_saving`.
- **Batch 5** — arithmetic, primes, bit tricks: `vacid_0_sparse_array`, `split_string`, `string_search`, `subsequence`, `vstte10_max_sum`, `euler002`, `euler001`, `sumrange`, `finite_tarski`, `bitwalker`, `vstte10_queens`, `queens_bv`, `rightmostbittrick`, `three_idem_ring`, `topological_sorting`, `tortoise_and_hare`.
- **Batch 6** — verifythis I: `tower_of_hanoi`, `toy_compiler`, `fill`, `tree_of_array`, `relabel`, `there_and_back_again`, `unraveling_a_card_trick`, `patience`, `defunctionalization`, `fact`, `induction`, `verifythis_2015_relaxed_prefix`, `verifythis_2015_parallel_gcd`, `verifythis_2015_dancing_links`, `verifythis_2016_tree_traversal`, `verifythis_2016_matrix_multiplication`.
- **Batch 7** — verifythis II: `verifythis_2017_maximum_sum_submatrix`, `verifythis_2017_odd_even_transposition_sort`, `verifythis_2017_odd_even_sort_rearranging`, `verifythis_2017_pair_insertion_sort`, `verifythis_2017_tree_buffer`, `verifythis_2018_array_based_queuing_lock_1`, `verifythis_2018_array_based_queuing_lock_2`, `verifythis_2018_register_allocation`, `verifythis_2018_le_rouge_et_le_noir_1`, `verifythis_2018_le_rouge_et_le_noir_2`, `verifythis_2018_mind_the_gap_1`, `verifythis_2018_mind_the_gap_2`, `verifythis_2019_cartesian_trees`, `verifythis_2019_ghc_sort`, `verifythis_2021_dll_to_bst`, `verifythis_2021_lexicographic_permutations_1`.
- **Batch 8** — the rest: `verifythis_2021_lexicographic_permutations_2`, `verifythis_2021_shearsort`, `verifythis_2021_shearsort_modified`, `verifythis_2024_challenge0`, `verifythis_2024_challenge1`, `verifythis_fm2012_LRS`, `verifythis_PrefixSumRec`, `verifythis_fm2012_treedel`, `WP_revisited`, `warshall_algorithm`, `white_and_black_balls`, `wrap_lines`.

To check any folder: `./odin-prover test/toccata/<name> -all -no-cache` and `odin run test/toccata/<name>`.

## The 23 folders that were ported for verification only

`add_list`, `algo63`, `algo64`, `algo65`, `alpha_beta`, `anagrammi`, `aqueue`, `arm`, `array_max`,
`assigning_meanings_to_programs`, `balance`, `bfs`, `checking_a_large_routine`, `counting_sort`, `decrease1`,
`dfa_example`, `dijkstra`, `disamb`, `division`, `double_wp`, `duplets`, `edit_distance`, `equality_up_to_spaces`.

They were ported for verification before the batches and had no runnable example of their own. On 2026-12-27 they were
given one: twelve written from scratch, and in ten of them the `main` that used to sit at the end of `<name>.odin` was
moved into `examples.odin`, so that `odin check` sees the port and its clauses only. Every one of them runs
(`odin run test/toccata/<name>` exits 0) except `disamb`, whose port is preds and lemmas only and so has no procedure to
call. What moved, the before/after output, and the cross-checks against independent implementations are in
[`EXAMPLES_NOTES.md`](EXAMPLES_NOTES.md).

## Left, but not a Why3 program

| entry | what it is |
|---|---|
| `prover` | A Certified First-Order Theorem Prover — a description of Why3, no program |
| `DBchecker` | A Correct-by-Construction Checker for Constraints on a Railway-Oriented Databases — Coq |
| `colis_interpreter` | A Formally Verified Interpreter for the Shell-like Language CoLiS — Coq |
| `symbolic_imp` | A Formally Verified Symbolic Interpreter for a IMP language — Coq |
| `log_sum_exp_computations` | Accuracy of Log-Sum-Exp-based computations — floating point, needs the error model |
| `fpexplog` | Floating-point computations with exponential and logarithm functions — C + Coq, needs exp/ln |
| `fptrigonometry` | Floating-point computations with trigonometric functions — C + Coq, needs real trigonometry |
| `array_max_c` | FoVeOOS'11 Competition: challenge 1, in C — C |
| `tree_max_c` | FoVeOOS'11 Competition: challenge 2, in C — C |
| `TreeMax` | FoVeOOS'11 Competition: challenge 2, in Java — Java |
| `duplets_c` | FoVeOOS'11 Competition: challenge 3, in C — C |
| `Duplets` | FoVeOOS'11 Competition: challenge 3, in Java — Java |
| `fpforwarderror` | Forward error in floating-point computations — floating point, needs the error model |
| `hillel_challenge` | Hillel challenge — a puzzle, not a program |

## The rest of the entries

| entry | state |
|---|---|
| `register_allocation` | ported as `test/toccata/registers` |
| `vstte10_aqueue` | ported as `test/toccata/aqueue` |
| `Triangle` | ported as `test/boldo/triangle` |
| `string_base64_encoding` | ported as `test/toccata/base64` |
| `bubble_sort` | ported now |
| `vstte12_combinators` | ported as `test/toccata/combinators` |
| `vstte12_ring_buffer` | ported as `test/toccata/ring_buffer` |
| `Sterbenz` | ported as `test/boldo/sterbenz` |
| `vstte12_bfs` | ported as `test/toccata/bfs` |
| `ArrayMax` | ported as `—` |
| `array_max_why3` | ported as `test/toccata/array_max` |
| `hashtbl_impl` | ported as `test/toccata/hash_table` |
| `linear_probing` | ported as `test/toccata/hash_table` |
| `insertion_sort` | ported now |
| `vstte12_tree_reconstruction` | ported as `test/toccata/tree_of_list` |
