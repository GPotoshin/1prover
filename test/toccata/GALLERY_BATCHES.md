# The 124 remaining Why3 gallery entries, in eight batches

Each batch is one working session. The method is in `GALLERY_STATUS.md`: `sh test/toccata/port_helper.sh <name>`
gives the Why3 source at `/tmp/gal/<name>.mlw`; the port is `test/toccata/<name>/<name>.odin` + `examples.odin`,
checked with `./odin-prover test/toccata/<name> -all -no-cache` and `odin run test/toccata/<name>`.

**The sources are already downloaded: 123 of the 124 names are in `/tmp/gal/<name>.mlw`.** Nothing here needs the
network, and nothing here should fetch: eight sessions fetching the same host is what got our address rate-limited.
The helper takes `examples/<name>.mlw` (or every file of `examples/<name>/`) from the GitHub mirror `AdaCore/why3`
first, the https wayback capture of the gallery page second. `hoare_logic_and_games` exists in neither.

A batch is done when every folder in it parses, its example runs, and each folder that is not proved says why in
its own `FRICTIONS.md`.

## Batch 1 — the sort and search classics

- `vacid_0_binary_heaps`
- `foveoos11_challenge1`
- `foveoos11_challenge2`
- `foveoos11_challenge3`
- `hoare_logic_and_games`
- `find`
- `huffman_with_two_queues`
- `i_cant_believe_it_can_sort`
- `linked_list_rev`
- `infinity_of_primes`
- `insertion_sort_list`
- `cubic_root`
- `isqrt`
- `isqrt_von_neumann`
- `inverse_in_place`
- `vstte10_inverting`

## Batch 2 — arrays, maxima and duplets

- `just_join`
- `kleene_algebra`
- `knuth_prime_numbers`
- `kmp`
- `koda_ruskey`
- `largest_prime_factor`
- `leftist_heap`
- `longest_increasing_subsequence`
- `max_matrix`
- `euler011`
- `maximum_subarray`
- `vacid_0_build_maze`
- `mccarthy`
- `mergesort_array`
- `mergesort_list`
- `mergesort_queue`

## Batch 3 — trees and lists

- `min_max`
- `mex`
- `array_most_frequent`
- `mutual_recursion`
- `optimal_replay`
- `pairing_heap`
- `pairing_heap_bin`
- `pancake_sorting`
- `pigeonhole`
- `sf`
- `proper_cuts`
- `queue_two_lists`
- `quicksort`
- `random_access_list`
- `vacid_0_red_black_trees`
- `residual`

## Batch 4 — maps, tables and hashes

- `remove_duplicate`
- `list_removal`
- `remove_duplicate_hash`
- `resizable_array`
- `ropes`
- `same_fringe`
- `schorr_waite`
- `schorr_waite_with_ghost_monitor`
- `schorr_waite_via_recursion`
- `vstte10_search_list`
- `selection_sort`
- `sieve`
- `skew_heaps`
- `snapshotable_trees`
- `vstte12_two_way_sort`
- `space_saving`

## Batch 5 — arithmetic, primes and bit tricks

- `vacid_0_sparse_array`
- `split_string`
- `string_search`
- `subsequence`
- `vstte10_max_sum`
- `euler002`
- `euler001`
- `sumrange`
- `finite_tarski`
- `bitwalker`
- `vstte10_queens`
- `queens_bv`
- `rightmostbittrick`
- `three_idem_ring`
- `topological_sorting`
- `tortoise_and_hare`

## Batch 6 — verifythis I

- `tower_of_hanoi`
- `toy_compiler`
- `fill`
- `tree_of_array`
- `relabel`
- `there_and_back_again`
- `unraveling_a_card_trick`
- `patience`
- `defunctionalization`
- `fact`
- `induction`
- `verifythis_2015_relaxed_prefix`
- `verifythis_2015_parallel_gcd`
- `verifythis_2015_dancing_links`
- `verifythis_2016_tree_traversal`
- `verifythis_2016_matrix_multiplication`

## Batch 7 — verifythis II

- `verifythis_2017_maximum_sum_submatrix`
- `verifythis_2017_odd_even_transposition_sort`
- `verifythis_2017_odd_even_sort_rearranging`
- `verifythis_2017_pair_insertion_sort`
- `verifythis_2017_tree_buffer`
- `verifythis_2018_array_based_queuing_lock_1`
- `verifythis_2018_array_based_queuing_lock_2`
- `verifythis_2018_register_allocation`
- `verifythis_2018_le_rouge_et_le_noir_1`
- `verifythis_2018_le_rouge_et_le_noir_2`
- `verifythis_2018_mind_the_gap_1`
- `verifythis_2018_mind_the_gap_2`
- `verifythis_2019_cartesian_trees`
- `verifythis_2019_ghc_sort`
- `verifythis_2021_dll_to_bst`
- `verifythis_2021_lexicographic_permutations_1`

## Batch 8 — the rest

- `verifythis_2021_lexicographic_permutations_2`
- `verifythis_2021_shearsort`
- `verifythis_2021_shearsort_modified`
- `verifythis_2024_challenge0`
- `verifythis_2024_challenge1`
- `verifythis_fm2012_LRS`
- `verifythis_PrefixSumRec`
- `verifythis_fm2012_treedel`
- `WP_revisited`
- `warshall_algorithm`
- `white_and_black_balls`
- `wrap_lines`
