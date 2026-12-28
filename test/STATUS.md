# Verification results

2026-12-28 · 235 units · **1822 declared propositions**

1273 proved, 6 trusted, 2 supposed, 154 wrong, 367 not proved, 20 not verified.

The table includes 9 inferred lemmas and 11 imported results for 1842 rows in total. Imports can appear in more than one unit.

36 proofs assume termination. A proof can also depend on trusted clauses, axioms or finite floats. Use the JSON notes for each proof to inspect its assumptions.

A **wrong** clause has a counterexample. **Not proved** means the search was inconclusive. **Not verified** means the verifier could not check the code or specification. Trusted and supposed statements are assumptions. Found lemmas are inferred.

Each unit ran with `-all -no-cache -jobs:1 -budget:5000 -timeout:240 -json`. A budget limits one search. The timeout covers the proof phase of a unit.

## Incomplete runs and reporting errors

None.

## Units

| Unit | Rows | Proved | Trusted or supposed | Found | Wrong | Not proved | Not verified | Seconds |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `test/advent` | 54 | 51 | 0 | 0 | 0 | 3 | 0 | 43.74 |
| `test/binary_search.odin` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.38 |
| `test/boldo` | 13 | 11 | 0 | 0 | 0 | 2 | 0 | 4.04 |
| `test/collections` | 10 | 10 | 0 | 0 | 0 | 0 | 0 | 0.48 |
| `test/constants` | 24 | 24 | 0 | 0 | 0 | 0 | 0 | 0.19 |
| `test/control_flow` | 34 | 34 | 0 | 0 | 0 | 0 | 0 | 0.30 |
| `test/lists` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0.18 |
| `test/logicgallery` | 80 | 80 | 0 | 0 | 0 | 0 | 0 | 2.75 |
| `test/max.odin` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.02 |
| `test/numbers` | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/old_in_requires` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.23 |
| `test/outside` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.10 |
| `test/primitive_recursion` | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 3.90 |
| `test/prover` | 39 | 38 | 1 | 0 | 0 | 0 | 0 | 11.16 |
| `test/recursion` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0.30 |
| `test/resolution` | 39 | 39 | 0 | 0 | 0 | 0 | 0 | 0.75 |
| `test/selection_sort.odin` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.35 |
| `test/selection_sort_permut.odin` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.18 |
| `test/self_formalisation` | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0.95 |
| `test/test.odin` | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0.72 |
| `test/toccata/WP_revisited` | 6 | 5 | 1 | 0 | 0 | 0 | 0 | 1.64 |
| `test/toccata/add_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.11 |
| `test/toccata/algo63` | 3 | 2 | 1 | 0 | 0 | 0 | 0 | 1.22 |
| `test/toccata/algo64` | 5 | 4 | 1 | 0 | 0 | 0 | 0 | 1.54 |
| `test/toccata/algo65` | 4 | 3 | 1 | 0 | 0 | 0 | 0 | 1.47 |
| `test/toccata/all_distinct` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.11 |
| `test/toccata/alpha_beta` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.52 |
| `test/toccata/amortization` | 14 | 12 | 0 | 2 | 0 | 0 | 0 | 3.33 |
| `test/toccata/anagrammi` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.16 |
| `test/toccata/aqueue` | 12 | 5 | 0 | 7 | 0 | 0 | 0 | 3.41 |
| `test/toccata/arm` | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0.80 |
| `test/toccata/array_max` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/array_most_frequent` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 5.01 |
| `test/toccata/array_of_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.16 |
| `test/toccata/assigning_meanings_to_programs` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.60 |
| `test/toccata/avl` | 21 | 21 | 0 | 0 | 0 | 0 | 0 | 12.49 |
| `test/toccata/balance` | 7 | 4 | 0 | 0 | 0 | 3 | 0 | 9.41 |
| `test/toccata/base64` | 8 | 6 | 0 | 0 | 0 | 2 | 0 | 7.10 |
| `test/toccata/bellman_ford` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 4.12 |
| `test/toccata/bfs` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 2.00 |
| `test/toccata/bignum` | 6 | 3 | 0 | 0 | 0 | 3 | 0 | 10.06 |
| `test/toccata/binary_heaps` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 3.37 |
| `test/toccata/binary_multiplication` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 2.64 |
| `test/toccata/binary_search` | 9 | 8 | 0 | 0 | 0 | 1 | 0 | 10.92 |
| `test/toccata/binary_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.55 |
| `test/toccata/binary_sqrt` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.46 |
| `test/toccata/binomial` | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 8.91 |
| `test/toccata/binomial_heap` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 5.94 |
| `test/toccata/bit_fields` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.29 |
| `test/toccata/bitcount` | 8 | 5 | 0 | 0 | 0 | 3 | 0 | 5.47 |
| `test/toccata/bitwalker` | 10 | 6 | 0 | 0 | 0 | 4 | 0 | 18.67 |
| `test/toccata/braun_trees` | 10 | 10 | 0 | 0 | 0 | 0 | 0 | 3.42 |
| `test/toccata/bresenham` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 4.80 |
| `test/toccata/bubble_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.09 |
| `test/toccata/checking_a_large_routine` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 9.79 |
| `test/toccata/coincidence_count` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 2.20 |
| `test/toccata/coincidence_count_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.43 |
| `test/toccata/colis` | 54 | 48 | 2 | 0 | 0 | 4 | 0 | 34.36 |
| `test/toccata/combinators` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.68 |
| `test/toccata/conjugate` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.48 |
| `test/toccata/counting_sort` | 11 | 7 | 0 | 0 | 0 | 4 | 0 | 10.41 |
| `test/toccata/cubic_root` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.98 |
| `test/toccata/cursor_examples` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0.89 |
| `test/toccata/decrease1` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 1.87 |
| `test/toccata/defunctionalization` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0.48 |
| `test/toccata/dfa_example` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.09 |
| `test/toccata/dfs` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.41 |
| `test/toccata/dijkstra` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 2.65 |
| `test/toccata/disamb` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.57 |
| `test/toccata/division` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.70 |
| `test/toccata/double_wp` | 8 | 3 | 0 | 0 | 0 | 5 | 0 | 18.19 |
| `test/toccata/duplets` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.15 |
| `test/toccata/dyck` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.21 |
| `test/toccata/edit_distance` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 9.57 |
| `test/toccata/equality_up_to_spaces` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 1.02 |
| `test/toccata/esterel` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.57 |
| `test/toccata/euler001` | 3 | 1 | 0 | 0 | 0 | 2 | 0 | 16.40 |
| `test/toccata/euler002` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 6.30 |
| `test/toccata/euler011` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 1.54 |
| `test/toccata/euler_sieve` | 25 | 23 | 0 | 0 | 0 | 2 | 0 | 12.26 |
| `test/toccata/ewd673` | 2 | 1 | 1 | 0 | 0 | 0 | 0 | 0.12 |
| `test/toccata/f_puzzle` | 4 | 3 | 1 | 0 | 0 | 0 | 0 | 0.92 |
| `test/toccata/fact` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 7.21 |
| `test/toccata/fenwick` | 6 | 5 | 0 | 0 | 0 | 1 | 0 | 6.10 |
| `test/toccata/fib_memo` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.12 |
| `test/toccata/fibonacci` | 15 | 14 | 0 | 0 | 0 | 1 | 0 | 14.56 |
| `test/toccata/fill` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.07 |
| `test/toccata/find` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 5.11 |
| `test/toccata/finite_tarski` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.12 |
| `test/toccata/flag` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 1.99 |
| `test/toccata/flag2` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 3.50 |
| `test/toccata/flexible_arrays` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 1.19 |
| `test/toccata/foveoos11_challenge1` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.07 |
| `test/toccata/foveoos11_challenge2` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.09 |
| `test/toccata/foveoos11_challenge3` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 15.66 |
| `test/toccata/gcd` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 2.49 |
| `test/toccata/gcd_bezout` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.14 |
| `test/toccata/generate_all_trees` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.75 |
| `test/toccata/gnome_sort` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 2.73 |
| `test/toccata/hash_table` | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 0.48 |
| `test/toccata/hoare` | 4 | 3 | 1 | 0 | 0 | 0 | 0 | 2.96 |
| `test/toccata/huffman_with_two_queues` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 5.29 |
| `test/toccata/i_cant_believe_it_can_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.12 |
| `test/toccata/induction` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/toccata/infinity_of_primes` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 35.93 |
| `test/toccata/insertion_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.34 |
| `test/toccata/insertion_sort_list` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 0.95 |
| `test/toccata/inverse_in_place` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 19.02 |
| `test/toccata/isqrt` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 2.62 |
| `test/toccata/isqrt_von_neumann` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 5.11 |
| `test/toccata/just_join` | 12 | 2 | 0 | 0 | 0 | 10 | 0 | 24.92 |
| `test/toccata/kleene_algebra` | 25 | 18 | 0 | 0 | 0 | 7 | 0 | 41.84 |
| `test/toccata/kmp` | 6 | 4 | 0 | 0 | 0 | 2 | 0 | 13.69 |
| `test/toccata/knuth_prime_numbers` | 4 | 1 | 0 | 0 | 0 | 3 | 0 | 18.25 |
| `test/toccata/koda_ruskey` | 4 | 2 | 2 | 0 | 0 | 0 | 0 | 0.28 |
| `test/toccata/largest_prime_factor` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 6.88 |
| `test/toccata/leftist_heap` | 7 | 3 | 0 | 0 | 0 | 4 | 0 | 4.32 |
| `test/toccata/linked_list_rev` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 1.77 |
| `test/toccata/list_removal` | 3 | 1 | 0 | 0 | 0 | 0 | 2 | 0.04 |
| `test/toccata/log_sum_exp` | 10 | 7 | 3 | 0 | 0 | 0 | 0 | 4.19 |
| `test/toccata/longest_increasing_subsequence` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.05 |
| `test/toccata/max_matrix` | 12 | 12 | 0 | 0 | 0 | 0 | 0 | 6.26 |
| `test/toccata/maximum_subarray` | 7 | 2 | 0 | 0 | 0 | 5 | 0 | 23.07 |
| `test/toccata/mccarthy` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.49 |
| `test/toccata/mergesort_array` | 8 | 2 | 0 | 0 | 0 | 6 | 0 | 24.08 |
| `test/toccata/mergesort_list` | 13 | 2 | 0 | 0 | 0 | 10 | 1 | 30.42 |
| `test/toccata/mergesort_queue` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.93 |
| `test/toccata/mex` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 19.65 |
| `test/toccata/min_max` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.51 |
| `test/toccata/mjrty` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.84 |
| `test/toccata/muller` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.51 |
| `test/toccata/multiprecision` | 23 | 17 | 0 | 0 | 0 | 6 | 0 | 53.88 |
| `test/toccata/mutual_recursion` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.07 |
| `test/toccata/my_cosine` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.08 |
| `test/toccata/nistonacci` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.10 |
| `test/toccata/optimal_replay` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 5.52 |
| `test/toccata/pairing_heap` | 12 | 12 | 0 | 0 | 0 | 0 | 0 | 0.78 |
| `test/toccata/pairing_heap_bin` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0.80 |
| `test/toccata/pancake_sorting` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 10.72 |
| `test/toccata/path_resolution` | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 5.20 |
| `test/toccata/patience` | 5 | 4 | 0 | 0 | 0 | 1 | 0 | 4.16 |
| `test/toccata/pigeonhole` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 15.05 |
| `test/toccata/power` | 5 | 0 | 0 | 0 | 0 | 5 | 0 | 44.81 |
| `test/toccata/proper_cuts` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 2.96 |
| `test/toccata/queens` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 3.98 |
| `test/toccata/queens_bv` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 9.14 |
| `test/toccata/queue_two_lists` | 11 | 6 | 0 | 0 | 0 | 5 | 0 | 5.30 |
| `test/toccata/quicksort` | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 5.44 |
| `test/toccata/random_access_list` | 17 | 5 | 0 | 0 | 1 | 11 | 0 | 43.19 |
| `test/toccata/registers` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 3.48 |
| `test/toccata/relabel` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/toccata/remove_duplicate` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.65 |
| `test/toccata/remove_duplicate_hash` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 9.14 |
| `test/toccata/residual` | 9 | 6 | 0 | 0 | 0 | 3 | 0 | 3.79 |
| `test/toccata/resizable_array` | 5 | 0 | 0 | 0 | 1 | 0 | 4 | 0.82 |
| `test/toccata/rightmostbittrick` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.46 |
| `test/toccata/ring_buffer` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.16 |
| `test/toccata/ropes` | 9 | 3 | 0 | 0 | 4 | 1 | 1 | 5.76 |
| `test/toccata/same_fringe` | 4 | 2 | 0 | 0 | 0 | 2 | 0 | 1.14 |
| `test/toccata/schorr_waite` | 2 | 1 | 0 | 0 | 0 | 0 | 1 | 0.03 |
| `test/toccata/schorr_waite_via_recursion` | 3 | 0 | 0 | 0 | 0 | 0 | 3 | 0.02 |
| `test/toccata/schorr_waite_with_ghost_monitor` | 3 | 0 | 0 | 0 | 0 | 2 | 1 | 1.10 |
| `test/toccata/selection_sort` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.23 |
| `test/toccata/sf` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 5.13 |
| `test/toccata/sieve` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 5.10 |
| `test/toccata/skew_heaps` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 2.27 |
| `test/toccata/snapshotable_trees` | 9 | 5 | 0 | 0 | 0 | 4 | 0 | 5.17 |
| `test/toccata/sorted_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.11 |
| `test/toccata/space_saving` | 4 | 3 | 0 | 0 | 0 | 1 | 0 | 12.14 |
| `test/toccata/split_string` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.13 |
| `test/toccata/sterbenz` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.02 |
| `test/toccata/string_hex_encoding` | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0.35 |
| `test/toccata/string_search` | 5 | 3 | 0 | 0 | 0 | 2 | 0 | 17.19 |
| `test/toccata/subsequence` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 6.25 |
| `test/toccata/sudoku` | 12 | 8 | 0 | 0 | 0 | 4 | 0 | 21.94 |
| `test/toccata/sudoku2` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.49 |
| `test/toccata/sumrange` | 5 | 1 | 0 | 0 | 0 | 4 | 0 | 24.39 |
| `test/toccata/symbolic` | 28 | 23 | 1 | 0 | 0 | 4 | 0 | 16.49 |
| `test/toccata/there_and_back_again` | 3 | 1 | 0 | 0 | 0 | 2 | 0 | 9.61 |
| `test/toccata/three_idem_ring` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.87 |
| `test/toccata/topological_sorting` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 7.54 |
| `test/toccata/tortoise_and_hare` | 3 | 1 | 0 | 0 | 0 | 2 | 0 | 23.55 |
| `test/toccata/tower_of_hanoi` | 3 | 1 | 0 | 0 | 0 | 2 | 0 | 8.52 |
| `test/toccata/toy_compiler` | 6 | 3 | 0 | 0 | 0 | 3 | 0 | 29.12 |
| `test/toccata/tree_height` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.92 |
| `test/toccata/tree_max` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.08 |
| `test/toccata/tree_of_array` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 5.35 |
| `test/toccata/tree_of_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.29 |
| `test/toccata/unraveling_a_card_trick` | 4 | 2 | 0 | 0 | 0 | 2 | 0 | 13.40 |
| `test/toccata/vacid_0_binary_heaps` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 2.95 |
| `test/toccata/vacid_0_build_maze` | 6 | 5 | 1 | 0 | 0 | 0 | 0 | 0.82 |
| `test/toccata/vacid_0_red_black_trees` | 20 | 10 | 0 | 0 | 0 | 10 | 0 | 53.41 |
| `test/toccata/vacid_0_sparse_array` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.19 |
| `test/toccata/verifythis_2015_dancing_links` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 5.62 |
| `test/toccata/verifythis_2015_parallel_gcd` | 3 | 0 | 0 | 0 | 0 | 3 | 0 | 20.88 |
| `test/toccata/verifythis_2015_relaxed_prefix` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 2.40 |
| `test/toccata/verifythis_2016_matrix_multiplication` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 5.18 |
| `test/toccata/verifythis_2016_tree_traversal` | 5 | 3 | 0 | 0 | 0 | 2 | 0 | 25.36 |
| `test/toccata/verifythis_2017_maximum_sum_submatrix` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 5.36 |
| `test/toccata/verifythis_2017_odd_even_sort_rearranging` | 4 | 3 | 0 | 0 | 0 | 1 | 0 | 23.93 |
| `test/toccata/verifythis_2017_odd_even_transposition_sort` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 5.68 |
| `test/toccata/verifythis_2017_pair_insertion_sort` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 5.11 |
| `test/toccata/verifythis_2017_tree_buffer` | 13 | 8 | 0 | 0 | 0 | 5 | 0 | 13.85 |
| `test/toccata/verifythis_2018_array_based_queuing_lock_1` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.21 |
| `test/toccata/verifythis_2018_array_based_queuing_lock_2` | 6 | 4 | 0 | 0 | 0 | 2 | 0 | 8.00 |
| `test/toccata/verifythis_2018_le_rouge_et_le_noir_1` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 19.97 |
| `test/toccata/verifythis_2018_le_rouge_et_le_noir_2` | 5 | 4 | 0 | 0 | 0 | 1 | 0 | 5.18 |
| `test/toccata/verifythis_2018_mind_the_gap_1` | 7 | 4 | 0 | 0 | 1 | 2 | 0 | 1.62 |
| `test/toccata/verifythis_2018_mind_the_gap_2` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.23 |
| `test/toccata/verifythis_2018_register_allocation` | 6 | 4 | 0 | 0 | 0 | 2 | 0 | 86.36 |
| `test/toccata/verifythis_2019_cartesian_trees` | 5 | 2 | 0 | 0 | 0 | 3 | 0 | 39.03 |
| `test/toccata/verifythis_2019_ghc_sort` | 6 | 4 | 0 | 0 | 0 | 1 | 1 | 25.06 |
| `test/toccata/verifythis_2021_dll_to_bst` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 9.90 |
| `test/toccata/verifythis_2021_lexicographic_permutations_1` | 3 | 1 | 0 | 0 | 0 | 2 | 0 | 21.40 |
| `test/toccata/verifythis_2021_lexicographic_permutations_2` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.94 |
| `test/toccata/verifythis_2021_shearsort` | 7 | 0 | 0 | 0 | 0 | 7 | 0 | 37.60 |
| `test/toccata/verifythis_2021_shearsort_modified` | 7 | 0 | 0 | 0 | 0 | 7 | 0 | 63.15 |
| `test/toccata/verifythis_2024_challenge0` | 8 | 3 | 0 | 0 | 0 | 5 | 0 | 6.00 |
| `test/toccata/verifythis_2024_challenge1` | 6 | 3 | 0 | 0 | 0 | 3 | 0 | 22.02 |
| `test/toccata/verifythis_PrefixSumRec` | 3 | 0 | 0 | 0 | 3 | 0 | 0 | 3.80 |
| `test/toccata/verifythis_fm2012_LRS` | 9 | 5 | 0 | 0 | 0 | 4 | 0 | 20.15 |
| `test/toccata/verifythis_fm2012_treedel` | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0.04 |
| `test/toccata/vstte10_inverting` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 11.34 |
| `test/toccata/vstte10_max_sum` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 5.07 |
| `test/toccata/vstte10_queens` | 6 | 4 | 0 | 0 | 0 | 2 | 0 | 11.95 |
| `test/toccata/vstte10_search_list` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.38 |
| `test/toccata/vstte12_two_way_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.09 |
| `test/toccata/warshall_algorithm` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 5.08 |
| `test/toccata/white_and_black_balls` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.06 |
| `test/toccata/word_common_factor` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.45 |
| `test/toccata/wrap_lines` | 3 | 2 | 0 | 0 | 0 | 1 | 0 | 5.51 |
| `test/together` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 1.08 |
| `test/two_sum.odin` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 5.19 |
| `test/why3` | 27 | 27 | 0 | 0 | 0 | 0 | 0 | 14.68 |
| `test/wrong` | 296 | 48 | 0 | 0 | 143 | 100 | 5 | 38.64 |

## Assumptions and conditional results

- `absolute` (test/boldo/average_c/average_c.odin 16) — **proved** — if no float is NaN or infinite
- `average` (test/boldo/average_c/average_c.odin 24) — **proved** — if no float is NaN or infinite
- `absolute` (test/boldo/average_s/average_s.odin 10) — **proved** — if no float is NaN or infinite
- `average` (test/boldo/average_s/average_s.odin 18) — **proved** — if no float is NaN or infinite
- `fabs_only` (test/boldo/discri/discri.odin 14) — **proved** — if no float is NaN or infinite
- `sign` (test/boldo/eps_line1/eps_line1.odin 16) — **proved** — if no float is NaN or infinite
- `eps_line` (test/boldo/eps_line1/eps_line1.odin 31) — **proved** — if no float is NaN or infinite
- `sign` (test/boldo/eps_line2/eps_line2.odin 16) — **proved** — if no float is NaN or infinite
- `eps_line` (test/boldo/eps_line2/eps_line2.odin 31) — **proved** — if no float is NaN or infinite
- `comput_seq` (test/boldo/rec_lin2/rec_lin2.odin 13) — **proved** — if no float is NaN or infinite
- `sterbenz` (test/boldo/sterbenz/sterbenz.odin 14) — **proved** — if no float is NaN or infinite
- `eighth_of_thousand` (test/numbers/enums_and_literals.odin 25) — **proved** — if no float is NaN or infinite
- `doubled` (test/numbers/enums_and_literals.odin 28) — **proved** — if no float is NaN or infinite
- `less_is_right` (test/primitive_recursion/primitive_recursion.odin 73) — **proved** — together with equal_is_right, or_is_right
- `equal_is_right` (test/primitive_recursion/primitive_recursion.odin 75) — **proved** — together with less_is_right, or_is_right
- `or_is_right` (test/primitive_recursion/primitive_recursion.odin 88) — **proved** — together with equal_is_right, less_is_right
- `skolemize` (test/prover/prover.odin 291) — **proved** — relying on the axiom choice
- `prepare` (test/prover/prover.odin 346) — **proved** — relying on the axiom choice
- `resolve` (test/prover/prover.odin 409) — **proved** — if it terminates
- `resolve_all` (test/prover/prover.odin 433) — **proved** — if it terminates
- `bind` (test/prover/prover.odin 463) — **proved** — if it terminates
- `unify` (test/prover/prover.odin 475) — **proved** — if it terminates
- `unify_all` (test/prover/prover.odin 498) — **proved** — if it terminates
- `avoid` (test/prover/prover.odin 595) — **proved** — if it terminates
- `all_avoided` (test/prover/prover.odin 603) — **proved** — if it terminates
- `avoid_repeating` (test/prover/prover.odin 612) — **proved** — if it terminates
- `avoid_on_branch` (test/prover/prover.odin 620) — **proved** — if it terminates
- `decompose` (test/prover/prover.odin 644) — **proved** — if it terminates
- `add_literal` (test/prover/prover.odin 670) — **proved** — if it terminates
- `close_leaf` (test/prover/prover.odin 688) — **proved** — if it terminates
- `continue_with` (test/prover/prover.odin 714) — **proved** — if it terminates
- `extend_branch` (test/prover/prover.odin 730) — **proved** — if it terminates
- `close_by_branch` (test/prover/prover.odin 741) — **proved** — if it terminates
- `select_formula` (test/prover/prover.odin 763) — **proved** — if it terminates
- `refute` (test/prover/prover.odin 782) — **proved** — if it terminates, relying on the axiom choice
- `choice` (test/prover/prover.odin 0) — **supposed** — assumed by declaration
- `wp_is_sound` (test/toccata/WP_revisited/WP_revisited.odin 327) — **trusted** — without a proof
- `sum_rec` (test/toccata/add_list/add_list.odin 40) — **proved** — if no float is NaN or infinite
- `sum_imp` (test/toccata/add_list/add_list.odin 53) — **proved** — if no float is NaN or infinite
- `random` (test/toccata/algo63/algo63.odin 25) — **proved** — trusting int_range
- `partition` (test/toccata/algo63/algo63.odin 42) — **proved** — trusting int_range
- `random` (test/toccata/algo64/algo64.odin 25) — **proved** — trusting int_range
- `partition` (test/toccata/algo64/algo64.odin 38) — **proved** — trusting int_range
- `quicksort` (test/toccata/algo64/algo64.odin 69) — **proved** — trusting int_range
- `qs` (test/toccata/algo64/algo64.odin 81) — **proved** — trusting int_range
- `random` (test/toccata/algo65/algo65.odin 26) — **proved** — trusting int_range
- `partition` (test/toccata/algo65/algo65.odin 39) — **proved** — trusting int_range
- `find` (test/toccata/algo65/algo65.odin 72) — **proved** — trusting int_range
- `path_l2_exit` (test/toccata/arm/arm.odin 100) — **proved** — if no ensure stops it in path_l2_exit
- `one_more` (test/toccata/colis/colis.odin 634) — **proved** — trusting run_builtin, split
- `more` (test/toccata/colis/colis.odin 644) — **proved** — trusting run_builtin, split
- `one_result_at` (test/toccata/colis/colis.odin 654) — **proved** — trusting run_builtin, split
- `one_result` (test/toccata/colis/colis.odin 664) — **proved** — trusting run_builtin, split
- `never_nothing` (test/toccata/colis/colis.odin 674) — **proved** — trusting run_builtin, split
- `not_works` (test/toccata/colis/colis.odin 688) — **proved** — trusting run_builtin, split
- `not_comes_from` (test/toccata/colis/colis.odin 696) — **proved** — trusting run_builtin, split
- `not_never_fails` (test/toccata/colis/colis.odin 703) — **proved** — trusting run_builtin, split
- `not_not_not` (test/toccata/colis/colis.odin 708) — **proved** — trusting run_builtin, split
- `not_from_three` (test/toccata/colis/colis.odin 715) — **proved** — trusting run_builtin, split
- `and_true` (test/toccata/colis/colis.odin 721) — **proved** — trusting run_builtin, split
- `and_false` (test/toccata/colis/colis.odin 726) — **proved** — trusting run_builtin, split
- `and_leaves` (test/toccata/colis/colis.odin 732) — **proved** — trusting run_builtin, split
- `and_comes_from` (test/toccata/colis/colis.odin 737) — **proved** — trusting run_builtin, split
- `or_true` (test/toccata/colis/colis.odin 745) — **proved** — trusting run_builtin, split
- `or_false` (test/toccata/colis/colis.odin 751) — **proved** — trusting run_builtin, split
- `or_leaves` (test/toccata/colis/colis.odin 756) — **proved** — trusting run_builtin, split
- `or_comes_from` (test/toccata/colis/colis.odin 761) — **proved** — trusting run_builtin, split
- `three_and_stops` (test/toccata/colis/colis.odin 778) — **proved** — trusting run_builtin, split
- `three_and_goes_on` (test/toccata/colis/colis.odin 786) — **proved** — trusting run_builtin, split
- `three_and_from_right` (test/toccata/colis/colis.odin 802) — **proved** — trusting run_builtin, split
- `three_and_to_left` (test/toccata/colis/colis.odin 810) — **proved** — trusting run_builtin, split
- `three_and_to_right` (test/toccata/colis/colis.odin 820) — **proved** — trusting run_builtin, split
- `three_or_stops` (test/toccata/colis/colis.odin 849) — **proved** — trusting run_builtin, split
- `three_or_goes_on` (test/toccata/colis/colis.odin 857) — **proved** — trusting run_builtin, split
- `three_or_from_right` (test/toccata/colis/colis.odin 873) — **proved** — trusting run_builtin, split
- `three_or_to_left` (test/toccata/colis/colis.odin 881) — **proved** — trusting run_builtin, split
- `three_or_to_right` (test/toccata/colis/colis.odin 891) — **proved** — trusting run_builtin, split
- `pipe_works` (test/toccata/colis/colis.odin 910) — **proved** — trusting run_builtin, split
- `pipe_comes_from` (test/toccata/colis/colis.odin 915) — **proved** — trusting run_builtin, split
- `pipe_to_the_right` (test/toccata/colis/colis.odin 921) — **proved** — trusting run_builtin, split
- `pipe_to_the_left` (test/toccata/colis/colis.odin 928) — **proved** — trusting run_builtin, split
- `process_in_process` (test/toccata/colis/colis.odin 935) — **proved** — trusting run_builtin, split
- `split` (test/toccata/colis/colis.odin 332) — **trusted** — without a proof
- `run_builtin` (test/toccata/colis/colis.odin 342) — **trusted** — without a proof
- `run` (test/toccata/colis/colis.odin 364) — **proved** — trusting run_builtin, split
- `run_call` (test/toccata/colis/colis.odin 470) — **proved** — trusting run_builtin, split
- `run_loop` (test/toccata/colis/colis.odin 500) — **proved** — trusting run_builtin, split
- `run_text` (test/toccata/colis/colis.odin 544) — **proved** — trusting run_builtin, split
- `run_words` (test/toccata/colis/colis.odin 582) — **proved** — trusting run_builtin, split
- `run_program` (test/toccata/colis/colis.odin 976) — **proved** — trusting run_builtin, split
- `value_of` (test/toccata/combinators/combinators.odin 49) — **proved** — if it terminates
- `search_rec` (test/toccata/decrease1/decrease1.odin 38) — **proved** — if it terminates
- `s` (test/toccata/ewd673/ewd673.odin 11) — **proved** — trusting int_max
- `is_at_least` (test/toccata/f_puzzle/f_puzzle.odin-prover 15) — **proved** — relying on the axiom f_grows
- `is_monotonic` (test/toccata/f_puzzle/f_puzzle.odin-prover 17) — **proved** — relying on the axiom f_grows
- `f_is_n` (test/toccata/f_puzzle/f_puzzle.odin-prover 19) — **proved** — relying on the axiom f_grows
- `f_grows` (test/toccata/f_puzzle/f_puzzle.odin-prover 0) — **supposed** — assumed by declaration
- `partition` (test/toccata/hoare/hoare.odin 17) — **proved** — trusting int_range
- `quicksort` (test/toccata/hoare/hoare.odin 44) — **proved** — trusting int_range
- `find` (test/toccata/hoare/hoare.odin 58) — **proved** — trusting int_range
- `copy_from_forest` (test/toccata/koda_ruskey/koda_ruskey.odin 330) — **trusted** — without a proof
- `product` (test/toccata/koda_ruskey/koda_ruskey.odin 351) — **trusted** — without a proof
- `sum_of` (test/toccata/log_sum_exp/log_sum_exp.odin 33) — **proved** — if no float is NaN or infinite
- `sum_of_exp` (test/toccata/log_sum_exp/log_sum_exp.odin 41) — **proved** — if no float is NaN or infinite, trusting exp_f64
- `log_sum_exp` (test/toccata/log_sum_exp/log_sum_exp.odin 50) — **proved** — if no float is NaN or infinite, trusting exp_f64, ln_f64
- `gaussian` (test/toccata/log_sum_exp/log_sum_exp.odin 66) — **proved** — if no float is NaN or infinite, trusting exp_f64
- `density` (test/toccata/log_sum_exp/log_sum_exp.odin 73) — **proved** — if no float is NaN or infinite, trusting exp_f64
- `log_density` (test/toccata/log_sum_exp/log_sum_exp.odin 106) — **proved** — if no float is NaN or infinite, trusting exp_f64, log2_f64
- `slse` (test/toccata/log_sum_exp/log_sum_exp.odin 113) — **proved** — if no float is NaN or infinite, trusting exp_f64, log2_f64
- `my_cosine` (test/toccata/my_cosine/my_cosine.odin 10) — **proved** — if no float is NaN or infinite
- `compile` (test/toccata/registers/registers.odin 120) — **proved** — if no ensure stops it in compile
- `needed` (test/toccata/registers/registers.odin 154) — **proved** — if no ensure stops it in needed
- `compile_best` (test/toccata/registers/registers.odin 171) — **proved** — if no ensure stops it in needed
- `difference` (test/toccata/sterbenz/sterbenz.odin 6) — **proved** — if no float is NaN or infinite
- `run` (test/toccata/symbolic/symbolic.odin 171) — **proved** — if it terminates
- `assigned` (test/toccata/symbolic/symbolic.odin 490) — **proved** — if no ensure stops it in assigned
- `is_possible` (test/toccata/symbolic/symbolic.odin 515) — **trusted** — without a proof
- `rand_below` (test/toccata/vacid_0_build_maze/vacid_0_build_maze.odin 97) — **proved** — trusting int_range
- `build_maze` (test/toccata/vacid_0_build_maze/vacid_0_build_maze.odin 110) — **proved** — if it terminates, trusting int_range
- `even_is_right` (test/together/together.odin-prover 8) — **proved** — together with odd_is_right
- `odd_is_right` (test/together/together.odin-prover 9) — **proved** — together with even_is_right
- `not_more` (test/together/together.odin-prover 30) — **proved** — together with not_more_of
- `not_more_of` (test/together/together.odin-prover 31) — **proved** — together with not_more
- `twice` (test/together/together.odin-prover 42) — **proved** — together with all_twice
- `all_twice` (test/together/together.odin-prover 43) — **proved** — together with twice
- `here` (test/together/together.odin-prover 47) — **proved** — together with there
- `there` (test/together/together.odin-prover 48) — **proved** — together with here
- `merge_sort` (test/why3/msort_list_permut.odin 48) — **proved** — if it terminates
- `same1` (test/wrong/circles.odin 6) — **proved** — if it terminates
- `same2` (test/wrong/circles.odin 8) — **proved** — if it terminates
- `down` (test/wrong/circles.odin 13) — **proved** — if it terminates
- `up` (test/wrong/circles.odin 16) — **proved** — if it terminates
- `turn1` (test/wrong/circles.odin 21) — **proved** — if it terminates
- `turn2` (test/wrong/circles.odin 24) — **proved** — if it terminates
- `three1` (test/wrong/circles.odin 29) — **proved** — if it terminates
- `three2` (test/wrong/circles.odin 32) — **proved** — if it terminates
- `three3` (test/wrong/circles.odin 35) — **proved** — if it terminates
- `said` (test/wrong/circles.odin 41) — **proved** — if it terminates
- `unsaid` (test/wrong/circles.odin 44) — **proved** — if it terminates
- `swap1` (test/wrong/circles.odin 49) — **proved** — if it terminates
- `swap2` (test/wrong/circles.odin 52) — **proved** — if it terminates
- `swap3` (test/wrong/circles.odin 55) — **proved** — if it terminates

## Refusals

A documented refusal counts toward coverage. It establishes no proof.
The [negative controls](wrong/FRICTIONS.md) are listed separately below.

### `test/advent`

- `shortest_way` (test/advent/day09.odin 20) — **not proved** — search budget exhausted — the return breaks 'ensures is_way(distances, city, left, result)'
- `best_cookie` (test/advent/day15.odin 28) — **not proved** — search budget exhausted — the return breaks 'ensures forall a in 0..=100, b in 0..=100 - a :: score(all, a, b, 100 - a - b) <= result'
- `cookie` (test/advent/day15.odin 38) — **not proved** — search budget exhausted — the return breaks 'ensures result == score(all, a, b, c)'

### `test/boldo`

- `dekker` (test/boldo/dekker/dekker.odin 11) — **not proved** — maybe the return breaks 'ensures x*y == xy + result'
- `malcolm1` (test/boldo/malcolm/malcolm.odin 10) — **not proved** — maybe the return breaks 'ensures result == 2'

### `test/test.odin`

- `max` (test/test.odin 6) — **wrong** — the return breaks 'ensures max(a, b) == a'

### `test/toccata/array_most_frequent`

- `most_frequent` (test/toccata/array_most_frequent/array_most_frequent.odin 11) — **not proved** — search budget exhausted — 'invariant c == count_equal(a, a[i - 1], 0, i)' isn't kept by an iteration

### `test/toccata/balance`

- `weigh` (test/toccata/balance/no_cheating.odin 21) — **not proved** — maybe the return breaks 'ensures result == (.Left if sum(balls, left) > sum(balls, right) else .Right if sum(balls, left) < sum(balls, right) else .Equal)'
- `solve3_blind` (test/toccata/balance/no_cheating.odin 35) — **not proved** — maybe the return breaks 'ensures is_lighter(balls, lo, lo + 3, result)'
- `solve8_blind` (test/toccata/balance/no_cheating.odin 48) — **not proved** — without solve3_blind, weigh

### `test/toccata/base64`

- `decode` (test/toccata/base64/base64.odin 72) — **not proved** — search budget exhausted — the return breaks 'ensures encoding(result, t)'
- `decode_encode` (test/toccata/base64/base64.odin 103) — **not proved** — without decode

### `test/toccata/bignum`

- `add_digit` (test/toccata/bignum/bignum.odin 51) — **not proved** — search budget exhausted — the return breaks 'ensures is_valid(result, base)'
- `add_with_carry` (test/toccata/bignum/bignum.odin 62) — **not proved** — without add_digit
- `add` (test/toccata/bignum/bignum.odin 74) — **not proved** — without add_with_carry

### `test/toccata/binary_search`

- `search_fast` (test/toccata/binary_search/binary_search.odin 109) — **not proved** — maybe 'invariant steps + (1 + log2(high - low) if low < high else 0) <= old(steps) + 1 + log2(len(a))' isn't kept by an iteration

### `test/toccata/bitcount`

- `count_32` (test/toccata/bitcount/bitcount.odin 13) — **not proved** — maybe the return breaks 'ensures result == intrinsics.count_ones(n)'
- `hamming_distance` (test/toccata/bitcount/bitcount.odin 24) — **not proved** — without count_32
- `with_parity` (test/toccata/bitcount/bitcount.odin 39) — **not proved** — without count_32

### `test/toccata/bitwalker`

- `peek` (test/toccata/bitwalker/bitwalker.odin 88) — **not proved** — search budget exhausted — the return breaks 'ensures start + width <= 8 * len(addr) ==> forall i in 0..<width :: bit(result, uint(i)) == nth8_stream(addr, start + width - i - 1)'
- `poke` (test/toccata/bitwalker/bitwalker.odin 113) — **not proved** — search budget exhausted — the return breaks 'ensures result == 0 ==> forall i in start..<start + width :: nth8_stream(addr, i) == bit(value, uint(width - i - 1 + start))'
- `peekthenpoke` (test/toccata/bitwalker/bitwalker.odin 131) — **not proved** — maybe the call of poke breaks its 'requires width < 64'
- `pokethenpeek` (test/toccata/bitwalker/bitwalker.odin 142) — **not proved** — maybe the call of poke breaks its 'requires width < 64'

### `test/toccata/bresenham`

- `closest` (test/toccata/bresenham/bresenham.odin 7) — **not proved** — search budget exhausted — what it says isn't always true
- `line` (test/toccata/bresenham/bresenham.odin 12) — **not proved** — without closest

### `test/toccata/checking_a_large_routine`

- `routine` (test/toccata/checking_a_large_routine/checking_a_large_routine.odin 19) — **not proved** — maybe 'invariant u == s * fact(r)' isn't kept by an iteration
- `routine2` (test/toccata/checking_a_large_routine/checking_a_large_routine.odin 36) — **not proved** — maybe the return breaks 'ensures result == fact(n)'

### `test/toccata/colis`

- `three_and_from_left` (test/toccata/colis/colis.odin 794) — **not proved** — search budget exhausted
- `and_and` (test/toccata/colis/colis.odin 830) — **not proved** — without three_and_from_left
- `three_or_from_left` (test/toccata/colis/colis.odin 865) — **not proved** — search budget exhausted
- `or_or` (test/toccata/colis/colis.odin 901) — **not proved** — without three_or_from_left

### `test/toccata/counting_sort`

- `emit_counts` (test/toccata/counting_sort/counting_sort.odin 85) — **not proved** — search budget exhausted — 'invariant forall f in 0..<k :: count_equal(a, f, 0, j) == (c[f] if f < v else (i if f == v else 0))' isn't kept by an iteration
- `in_place_counting_sort` (test/toccata/counting_sort/counting_sort.odin 109) — **not proved** — without emit_counts
- `emit_counts_out` (test/toccata/counting_sort/counting_sort.odin 122) — **not proved** — search budget exhausted — 'invariant forall f in 0..<k :: count_equal(b, f, 0, j) == (c[f] if f < v else (i if f == v else 0))' isn't kept by an iteration
- `counting_sort` (test/toccata/counting_sort/counting_sort.odin 146) — **not proved** — without emit_counts_out

### `test/toccata/double_wp`

- `loops` (test/toccata/double_wp/double_wp.odin 188) — **not proved** — search budget exhausted — what it says isn't always true
- `compile_expression` (test/toccata/double_wp/double_wp.odin 116) — **not proved** — search budget exhausted — the return breaks 'ensures computes(result, e)'
- `compile_condition` (test/toccata/double_wp/double_wp.odin 151) — **not proved** — search budget exhausted — the return breaks 'ensures decides(result, c, jump_if, offset)'
- `compile` (test/toccata/double_wp/double_wp.odin 198) — **not proved** — search budget exhausted — the return breaks 'ensures does_it(result, c)'
- `compile_program` (test/toccata/double_wp/double_wp.odin 223) — **not proved** — without compile

### `test/toccata/euler001`

- `solve` (test/toccata/euler001/euler001.odin 32) — **not proved** — search budget exhausted — the return breaks 'ensures result == sum_multiple_3_5_lt(n)'
- `by_loop` (test/toccata/euler001/euler001.odin 42) — **not proved** — maybe 'invariant sum == sum_multiple_3_5_lt(i)' isn't kept by an iteration

### `test/toccata/euler002`

- `f` (test/toccata/euler002/euler002.odin 26) — **not proved** — search budget exhausted — 'invariant y == fib_even(n + 1)' isn't kept by an iteration
- `run` (test/toccata/euler002/euler002.odin 52) — **not proved** — maybe the return breaks 'ensures result == 4613732'

### `test/toccata/euler_sieve`

- `cross_out` (test/toccata/euler_sieve/euler_sieve.odin 96) — **not proved** — search budget exhausted — 'invariant has_products(at(a, start), a, h, a[p])' doesn't hold before the loop
- `euler_sieve` (test/toccata/euler_sieve/euler_sieve.odin 211) — **not proved** — search budget exhausted — 'invariant is_crossed_out_below(a, 2 * h + 1)' isn't kept by an iteration

### `test/toccata/fact`

- `fact_rec` (test/toccata/fact/fact.odin 15) — **not proved** — search budget exhausted — the return breaks 'ensures result == fact(x)'

### `test/toccata/fenwick`

- `query` (test/toccata/fenwick/fenwick.odin 48) — **not proved** — search budget exhausted — 'invariant result + sum(tree, low, high) == sum(tree, len(tree) / 2 + from, len(tree) / 2 + to)' isn't kept by an iteration

### `test/toccata/fibonacci`

- `fast` (test/toccata/fibonacci/logarithm.odin 12) — **not proved** — search budget exhausted — the return breaks 'ensures b == fib(n)'

### `test/toccata/find`

- `find` (test/toccata/find/find.odin 34) — **not proved** — search budget exhausted — an iteration makes nothing smaller

### `test/toccata/foveoos11_challenge3`

- `two_equal_elements` (test/toccata/foveoos11_challenge3/foveoos11_challenge3.odin 18) — **not proved** — maybe the return breaks 'ensures v1 != v2'

### `test/toccata/huffman_with_two_queues`

- `huffman_coding` (test/toccata/huffman_with_two_queues/huffman_with_two_queues.odin 24) — **not proved** — search budget exhausted — 'invariant sum_range(x, x_from, x_len) + sum_range(y, y_from, y_len) == sum_range(s, 0, len(s))' doesn't hold before the loop

### `test/toccata/infinity_of_primes`

- `infinity_of_primes` (test/toccata/infinity_of_primes/infinity_of_primes.odin 37) — **not proved** — maybe 'invariant x >= 1' isn't kept by an iteration

### `test/toccata/insertion_sort_list`

- `insert` (test/toccata/insertion_sort_list/insertion_sort_list.odin 31) — **not proved** — maybe the return breaks 'ensures sorted_list(result)'
- `insertion_sort` (test/toccata/insertion_sort_list/insertion_sort_list.odin 43) — **not proved** — without insert

### `test/toccata/inverse_in_place`

- `inverse_in_place` (test/toccata/inverse_in_place/inverse_in_place.odin 36) — **not proved** — maybe 'invariant loopinvariant(old(a), a, m, m, n)' isn't kept by an iteration

### `test/toccata/isqrt_von_neumann`

- `isqrt32` (test/toccata/isqrt_von_neumann/isqrt_von_neumann.odin 25) — **not proved** — search budget exhausted — 'invariant Zahl(bits_g) == (0 if m == 0 else pow2(Zahl(m) - 1))' doesn't hold before the loop

### `test/toccata/just_join`

- `rotate_left` (test/toccata/just_join/just_join.odin 114) — **not proved** — maybe the return breaks 'ensures bst(result)'
- `rotate_right` (test/toccata/just_join/just_join.odin 126) — **not proved** — maybe the return breaks 'ensures bst(result)'
- `join_right` (test/toccata/just_join/just_join.odin 140) — **not proved** — maybe the call of join_right breaks its 'requires tree_lt(l, x)'
- `join_left` (test/toccata/just_join/just_join.odin 165) — **not proved** — maybe the call of join_left breaks its 'requires lt_tree(x, r)'
- `join` (test/toccata/just_join/just_join.odin 190) — **not proved** — maybe the return breaks 'ensures height(result) <= 1 + max(height(l), height(r))'
- `split` (test/toccata/just_join/just_join.odin 207) — **not proved** — without join
- `insert` (test/toccata/just_join/just_join.odin 227) — **not proved** — without join, split
- `split_last` (test/toccata/just_join/just_join.odin 239) — **not proved** — maybe the return breaks 'ensures tree_lt(r, m)'
- `join2` (test/toccata/just_join/just_join.odin 253) — **not proved** — maybe the call of join breaks its 'requires lt_tree(x, r)'
- `delete` (test/toccata/just_join/just_join.odin 266) — **not proved** — without join2, split

### `test/toccata/kleene_algebra`

- `assoc_mul` (test/toccata/kleene_algebra/kleene_algebra.odin 366) — **not proved** — search budget exhausted — what it says isn't always true
- `star_unfold_left` (test/toccata/kleene_algebra/kleene_algebra.odin 504) — **not proved** — search budget exhausted — what it says isn't always true
- `star_unfold_right` (test/toccata/kleene_algebra/kleene_algebra.odin 514) — **not proved** — search budget exhausted — what it says isn't always true
- `mul` (test/toccata/kleene_algebra/kleene_algebra.odin 229) — **not proved** — search budget exhausted — an index of 's1' is out of bounds
- `power` (test/toccata/kleene_algebra/kleene_algebra.odin 265) — **not proved** — without mul
- `sum_pow` (test/toccata/kleene_algebra/kleene_algebra.odin 285) — **not proved** — without power
- `star` (test/toccata/kleene_algebra/kleene_algebra.odin 320) — **not proved** — without mul

### `test/toccata/kmp`

- `initnext` (test/toccata/kmp/kmp.odin 60) — **not proved** — 'invariant forall z in j + 1..<i + 1 :: !matches(p, i + 1 - z, p, 0, z)' doesn't hold before the loop
- `kmp` (test/toccata/kmp/kmp.odin 95) — **not proved** — search budget exhausted — 'invariant forall k in 0..<i - j :: !matches(a, k, p, 0, m)' isn't kept by an iteration

### `test/toccata/knuth_prime_numbers`

- `bertrand_postulate` (test/toccata/knuth_prime_numbers/knuth_prime_numbers.odin 33) — **not proved** — maybe what it says isn't always true
- `test` (test/toccata/knuth_prime_numbers/knuth_prime_numbers.odin 59) — **not proved** — search budget exhausted — the call of test breaks its 'requires n < 2 * p[j - 1]'
- `prime_numbers` (test/toccata/knuth_prime_numbers/knuth_prime_numbers.odin 73) — **not proved** — search budget exhausted — 'invariant first_primes(p, j)' isn't kept by an iteration

### `test/toccata/largest_prime_factor`

- `smallest_divisor` (test/toccata/largest_prime_factor/largest_prime_factor.odin 38) — **not proved** — maybe the call of smallest_divisor breaks its 'requires forall i in 2..<d :: !divides(i, n)'
- `largest_prime_factor` (test/toccata/largest_prime_factor/largest_prime_factor.odin 54) — **not proved** — search budget exhausted — 'invariant forall i: Zahl :: divides(i, target) && i >= 2 ==> i >= factor && divides(i, n)' doesn't hold before the loop

### `test/toccata/leftist_heap`

- `merge` (test/toccata/leftist_heap/leftist_heap.odin 97) — **not proved** — maybe the call of make_n breaks its 'requires le_root(x, r)'
- `insert` (test/toccata/leftist_heap/leftist_heap.odin 113) — **not proved** — without merge
- `find_min` (test/toccata/leftist_heap/leftist_heap.odin 121) — **not proved** — maybe the return breaks 'ensures is_minimum(result, h)'
- `delete_min` (test/toccata/leftist_heap/leftist_heap.odin 132) — **not proved** — without merge

### `test/toccata/linked_list_rev`

- `app` (test/toccata/linked_list_rev/linked_list_rev.odin 22) — **not proved** — maybe the return breaks 'ensures segment(next, result)'
- `in_place_reverse` (test/toccata/linked_list_rev/linked_list_rev.odin 41) — **not proved** — maybe 'invariant segment(next, r)' isn't kept by an iteration

### `test/toccata/list_removal`

- `remove1` (test/toccata/list_removal/list_removal.odin 25) — **not verified** — assigning to 'next' of something other than a local struct isn't supported
- `remove2` (test/toccata/list_removal/list_removal.odin 49) — **not verified** — assigning to 'next' of something other than a local struct isn't supported

### `test/toccata/maximum_subarray`

- `algo3` (test/toccata/maximum_subarray/maximum_subarray.odin 121) — **not proved** — search budget exhausted — an index of 'a' is out of bounds
- `algo3_top` (test/toccata/maximum_subarray/maximum_subarray.odin 175) — **not proved** — without algo3
- `algo4` (test/toccata/maximum_subarray/maximum_subarray.odin 186) — **not proved** — search budget exhausted — 'invariant forall l2 in 0..=i, h2 in l2..=i :: sum_of(a, l2, h2) <= ms' isn't kept by an iteration
- `algo5` (test/toccata/maximum_subarray/maximum_subarray.odin 219) — **not proved** — search budget exhausted — 'invariant forall l in 0..=i, h in l..=i :: sum_of(a, l, h) <= maxsum' isn't kept by an iteration
- `max_prod` (test/toccata/maximum_subarray/maximum_subarray.odin 250) — **not proved** — search budget exhausted — 'invariant forall l in 0..=i :: 0 <= prod(a, l, i) ==> prod(a, l, i) <= curmaxp' isn't kept by an iteration

### `test/toccata/mergesort_array`

- `merge` (test/toccata/mergesort_array/mergesort_array.odin 44) — **not proved** — maybe the return breaks 'ensures forall v: Zahl :: count_equal(a, v, l, r) == count_equal(tmp, v, l, m) + count_equal(tmp, v, m, r)'
- `merge_using` (test/toccata/mergesort_array/mergesort_array.odin 74) — **not proved** — maybe the call of merge breaks its 'requires is_sorted(tmp, m, r)'
- `mergesort_rec` (test/toccata/mergesort_array/mergesort_array.odin 93) — **not proved** — maybe the call of merge_using breaks its 'requires is_sorted(a, l, m)'
- `top_down_mergesort` (test/toccata/mergesort_array/mergesort_array.odin 107) — **not proved** — without mergesort_rec
- `bottom_up_mergesort` (test/toccata/mergesort_array/mergesort_array.odin 118) — **not proved** — search budget exhausted — the call of merge_using breaks its 'requires is_sorted(a, l, m)'
- `natural_mergesort` (test/toccata/mergesort_array/mergesort_array.odin 168) — **not proved** — search budget exhausted — 'invariant is_permutation(old(a), a)' isn't kept by an iteration

### `test/toccata/mergesort_list`

- `merge` (test/toccata/mergesort_list/mergesort_list.odin 75) — **not proved** — maybe the return breaks 'ensures sorted(result)'
- `merge_aux` (test/toccata/mergesort_list/mergesort_list.odin 94) — **not proved** — search budget exhausted — the return breaks 'ensures sorted(result)'
- `merge_eff` (test/toccata/mergesort_list/mergesort_list.odin 107) — **not proved** — without merge_aux
- `split` (test/toccata/mergesort_list/mergesort_list.odin 117) — **not proved** — maybe the return breaks 'ensures 1 <= length(r1)'
- `split_aux` (test/toccata/mergesort_list/mergesort_list.odin 127) — **not proved** — maybe the return breaks 'ensures permut(append(r1, r2), append(l1, append(l2, l)))'
- `mergesort` (test/toccata/mergesort_list/mergesort_list.odin 136) — **not proved** — maybe the return breaks 'ensures permut(result, l)'
- `rev_merge` (test/toccata/mergesort_list/mergesort_list.odin 152) — **not proved** — search budget exhausted — the return breaks 'ensures sorted(reverse(result))'
- `rev_merge_rev` (test/toccata/mergesort_list/mergesort_list.odin 169) — **not proved** — search budget exhausted — the return breaks 'ensures sorted(result)'
- `sort` (test/toccata/mergesort_list/mergesort_list.odin 195) — **not proved** — search budget exhausted — the call of rev_sort breaks its 'requires n <= length(l)'
- `rev_sort` (test/toccata/mergesort_list/mergesort_list.odin 220) — **not proved** — search budget exhausted — the call of sort breaks its 'requires n <= length(l)'
- `mergesort_ocaml` (test/toccata/mergesort_list/mergesort_list.odin 238) — **not verified** — in list_length — a loop in a procedure without clauses isn't supported

### `test/toccata/mex`

- `mex` (test/toccata/mex/mex.odin 22) — **not proved** — maybe the return breaks 'ensures !mem(result, a)'
- `mex_in_place` (test/toccata/mex/mex.odin 63) — **not proved** — search budget exhausted — an iteration makes nothing smaller

### `test/toccata/multiprecision`

- `div_limb` (test/toccata/multiprecision/div.odin 8) — **not proved** — maybe 'invariant (value(result, len(a)) - value(result, i + 1)) * x + rest * power(i + 1) + value(a, i + 1) == value(a, len(a))' isn't kept by an iteration
- `mul_limb` (test/toccata/multiprecision/mul.odin 8) — **not proved** — maybe the return breaks 'ensures value(result, len(a)) + carry * power(len(a)) == value(a, len(a)) * x'
- `add_mul_limb` (test/toccata/multiprecision/mul.odin 21) — **not proved** — maybe the return breaks 'ensures value(result, len(a)) + carry * power(len(a)) == value(old(result), len(a)) + value(a, len(a)) * x'
- `sub_mul_limb` (test/toccata/multiprecision/mul.odin 35) — **not proved** — maybe the return breaks 'ensures value(result, len(a)) - borrow * power(len(a)) == value(old(result), len(a)) - value(a, len(a)) * x'
- `mul` (test/toccata/multiprecision/mul.odin 49) — **not proved** — maybe the return breaks 'ensures value(result, len(result)) == value(a, len(a)) * value(b, len(b))'
- `mul_signed` (test/toccata/multiprecision/signed.odin 22) — **not proved** — maybe the return breaks 'ensures with_sign(value(result, len(result)), is_negative) == with_sign(value(a, len(a)), a_negative) * with_sign(value(b, len(b)), b_negative)'

### `test/toccata/optimal_replay`

- `distance_all` (test/toccata/optimal_replay/optimal_replay.odin 33) — **not proved** — search budget exhausted — 'invariant forall k in 1..<i :: g[g[k]] < f[k] && f[k] <= g[k] && g[k] < k && 0 < d[k] && d[k] == d[g[k]] + 1' isn't kept by an iteration
- `replay` (test/toccata/optimal_replay/optimal_replay.odin 69) — **not proved** — maybe the return breaks 'ensures distance(f, result, n - 1)'

### `test/toccata/pancake_sorting`

- `flip` (test/toccata/pancake_sorting/pancake_sorting.odin 32) — **not proved** — maybe 'invariant flip_after(a, old(a), i, k)' isn't kept by an iteration
- `pancake_sort` (test/toccata/pancake_sorting/pancake_sorting.odin 47) — **not proved** — search budget exhausted — 'invariant forall j1 in 0..<i, j2 in i..<len(a) :: a[j1] >= a[j2]' isn't kept by an iteration

### `test/toccata/patience`

- `play_game` (test/toccata/patience/patience.odin 122) — **not proved** — maybe the return breaks 'ensures forall s: ^Cards :: increasing(s) && subsequence(s, input) ==> pile_length(s) <= count_piles(result)'

### `test/toccata/pigeonhole`

- `pigeonhole` (test/toccata/pigeonhole/pigeonhole.odin 23) — **not proved** — maybe the return breaks 'ensures 0 <= i1'

### `test/toccata/power`

- `of_sum` (test/toccata/power/power.odin 7) — **not proved** — maybe what it says isn't always true
- `of_square` (test/toccata/power/power.odin 8) — **not proved** — maybe what it says isn't always true
- `fast_exp` (test/toccata/power/power.odin 13) — **not proved** — search budget exhausted — the return breaks 'ensures result == power(x, n)'
- `fast_exp_with` (test/toccata/power/power.odin 22) — **not proved** — search budget exhausted — the call of fast_exp_with breaks its 'requires fits(x, n)'
- `fast_exp_by_loop` (test/toccata/power/power.odin 32) — **not proved** — search budget exhausted — 'invariant q * e <= n' isn't kept by an iteration

### `test/toccata/proper_cuts`

- `proper_cuts_of` (test/toccata/proper_cuts/proper_cuts.odin 65) — **not proved** — maybe the return breaks 'ensures proper_cuts(result, l)'

### `test/toccata/queens_bv`

- `t` (test/toccata/queens_bv/queens_bv.odin 51) — **not proved** — maybe 'invariant f >= 0' isn't kept by an iteration
- `queens` (test/toccata/queens_bv/queens_bv.odin 76) — **not proved** — maybe the return breaks 'ensures result <= 1 << 24'

### `test/toccata/queue_two_lists`

- `peek` (test/toccata/queue_two_lists/queue_two_lists.odin 68) — **not proved** — maybe a pointer is nil at its field 'rear'
- `pop` (test/toccata/queue_two_lists/queue_two_lists.odin 78) — **not proved** — without reverse
- `length_of` (test/toccata/queue_two_lists/queue_two_lists.odin 105) — **not proved** — maybe the return breaks 'ensures result == size(q)'
- `reverse` (test/toccata/queue_two_lists/queue_two_lists.odin 117) — **not proved** — maybe 'invariant rev_prefix(old(l), k, result)' isn't kept by an iteration
- `transfer` (test/toccata/queue_two_lists/queue_two_lists.odin 145) — **not proved** — without reverse

### `test/toccata/random_access_list`

- `size` (test/toccata/random_access_list/random_access_list.odin 153) — **not proved** — maybe the return breaks 'ensures len(content(l)) == result * two(lev(l))'
- `push` (test/toccata/random_access_list/random_access_list.odin 166) — **wrong** — the call of push breaks its 'requires block_depth(block) == lev(l)'
- `cons` (test/toccata/random_access_list/random_access_list.odin 178) — **not proved** — maybe the call of push breaks its 'requires sized(l) * two(lev(l)) <= max(int)'
- `lookup` (test/toccata/random_access_list/random_access_list.odin 188) — **not proved** — maybe the return breaks 'ensures result.value == list_element(content(l), i * two(lev(l)))'
- `value_at` (test/toccata/random_access_list/random_access_list.odin 203) — **not proved** — maybe the call of lookup breaks its 'requires i < sized(l)'
- `tail` (test/toccata/random_access_list/random_access_list.odin 213) — **not proved** — search budget exhausted — the return breaks 'ensures content(result) == list_rest(content(l), two(lev(l)))'
- `update` (test/toccata/random_access_list/random_access_list.odin 227) — **not proved** — search budget exhausted — the return breaks 'ensures content(result) == put_all(content(l), i * two(lev(l)), flattened(y, nil))'
- `update_value` (test/toccata/random_access_list/random_access_list.odin 245) — **not proved** — maybe the call of update breaks its 'requires i < sized(l)'
- `leaves` (test/toccata/random_access_list/random_access_list.odin 253) — **not proved** — maybe the call of leaves makes nothing smaller
- `change_at` (test/toccata/random_access_list/random_access_list.odin 266) — **not proved** — maybe the call of change_at makes nothing smaller
- `going_down` (test/toccata/random_access_list/random_access_list.odin 282) — **not proved** — maybe the call of change_at breaks its 'requires at < block_length(b)'
- `fupdate` (test/toccata/random_access_list/random_access_list.odin 296) — **not proved** — maybe the call of going_down breaks its 'requires i < sized(l)'

### `test/toccata/remove_duplicate_hash`

- `remove_duplicate` (test/toccata/remove_duplicate_hash/remove_duplicate_hash.odin 18) — **not proved** — maybe 'invariant nodup(r, j)' isn't kept by an iteration

### `test/toccata/residual`

- `accepts_epsilon` (test/toccata/residual/residual.odin 107) — **not proved** — maybe the return breaks 'ensures forall w: string, from: Zahl :: result == mem_r(w, from, from, r)'
- `residual` (test/toccata/residual/residual.odin 132) — **not proved** — maybe the return breaks 'ensures forall w: string :: mem_w(w, result) == mem_first(c, w, r)'
- `decide_mem` (test/toccata/residual/residual.odin 163) — **not proved** — maybe 'invariant forall from: Zahl :: mem_r(w, from, len(w), r2) == mem_r(w, from, len(w), r)' isn't kept by an iteration

### `test/toccata/resizable_array`

- `make_rarray` (test/toccata/resizable_array/resizable_array.odin 24) — **not verified** — a clause can't use 'RArray', because the type of its field 'data' can't be in a struct: a slice
- `get` (test/toccata/resizable_array/resizable_array.odin 36) — **wrong** — it stops here, Bounds check failed: 0 is out of range 0..<0
- `set` (test/toccata/resizable_array/resizable_array.odin 46) — **not verified** — writing through or retaining read-only slice 'r.data' isn't supported
- `resize_to` (test/toccata/resizable_array/resizable_array.odin 57) — **not verified** — writing through or retaining read-only slice 'r.data' isn't supported
- `append_to` (test/toccata/resizable_array/resizable_array.odin 80) — **not verified** — a clause can't use 'RArray', because the type of its field 'data' can't be in a struct: a slice

### `test/toccata/ropes`

- `get` (test/toccata/ropes/ropes.odin 73) — **wrong** — the call of get breaks its 'requires i < rope_len(r)'
- `concat` (test/toccata/ropes/ropes.odin 84) — **wrong** — the return breaks 'ensures rope_len(result) == rope_len(r1) + rope_len(r2)'
- `sub` (test/toccata/ropes/ropes.odin 96) — **wrong** — the call of sub breaks its 'requires incount(r)'
- `insert` (test/toccata/ropes/ropes.odin 119) — **not verified** — in fibonacci — a loop in a procedure without clauses isn't supported
- `insert_leaves` (test/toccata/ropes/ropes.odin 134) — **wrong** — the call of insert breaks its 'requires q_len(q, i, len(q)) + rope_len(r) < fib(len(q))'
- `balance` (test/toccata/ropes/ropes.odin 149) — **not proved** — maybe the call of concat breaks its 'requires rope_len(r1) + rope_len(r2) <= 1_000_000_000'

### `test/toccata/same_fringe`

- `eq_enum` (test/toccata/same_fringe/same_fringe.odin 58) — **not proved** — maybe the return breaks 'ensures result == (enum_length(e1) == enum_length(e2) && forall i in 0..<enum_length(e1) :: nth_enum(e1, i) == nth_enum(e2, i))'
- `same_fringe` (test/toccata/same_fringe/same_fringe.odin 68) — **not proved** — without eq_enum

### `test/toccata/schorr_waite`

- `schorr_waite` (test/toccata/schorr_waite/schorr_waite.odin 26) — **not verified** — assigning to 'right' of something other than a local struct isn't supported

### `test/toccata/schorr_waite_via_recursion`

- `body` (test/toccata/schorr_waite_via_recursion/schorr_waite_via_recursion.odin 46) — **not verified** — a clause can't use 'Marking', because the type of its field 't' can't be in a struct: 'Node' has the field 'kids', which is a slice
- `aux` (test/toccata/schorr_waite_via_recursion/schorr_waite_via_recursion.odin 94) — **not verified** — a clause can't use 'Marking', because the type of its field 't' can't be in a struct: 'Node' has the field 'kids', which is a slice
- `schorr_waite` (test/toccata/schorr_waite_via_recursion/schorr_waite_via_recursion.odin 110) — **not verified** — a clause can't use 'Node', because the type of its field 'kids' can't be in a struct: a slice

### `test/toccata/schorr_waite_with_ghost_monitor`

- `step` (test/toccata/schorr_waite_with_ghost_monitor/schorr_waite_with_ghost_monitor.odin 31) — **not verified** — assigning to 'right' of something other than a local struct isn't supported
- `monitor` (test/toccata/schorr_waite_with_ghost_monitor/schorr_waite_with_ghost_monitor.odin 75) — **not proved** — maybe the call of monitor makes nothing smaller
- `schorr_waite` (test/toccata/schorr_waite_with_ghost_monitor/schorr_waite_with_ghost_monitor.odin 88) — **not proved** — maybe the return breaks 'ensures root.mark'

### `test/toccata/sieve`

- `sieve` (test/toccata/sieve/sieve.odin 17) — **not proved** — search budget exhausted — 'invariant forall j in 2..<i :: t[j] ==> is_prime(j)' isn't kept by an iteration

### `test/toccata/snapshotable_trees`

- `bst_mem` (test/toccata/snapshotable_trees/snapshotable_trees.odin 53) — **not proved** — maybe the return breaks 'ensures result == mem(x, t)'
- `bst_add` (test/toccata/snapshotable_trees/snapshotable_trees.odin 66) — **not proved** — maybe the return breaks 'ensures bst(result)'
- `add` (test/toccata/snapshotable_trees/snapshotable_trees.odin 115) — **not proved** — without bst_add, bst_mem
- `contains` (test/toccata/snapshotable_trees/snapshotable_trees.odin 125) — **not proved** — without bst_mem

### `test/toccata/space_saving`

- `space_saving` (test/toccata/space_saving/space_saving.odin 65) — **not proved** — maybe 'invariant forall i in 0..<k :: c[i] >= 0' isn't kept by an iteration

### `test/toccata/string_search`

- `search2` (test/toccata/string_search/string_search.odin 59) — **not proved** — maybe 'invariant forall j in 0..<i :: !matches(pat, text, j)' isn't kept by an iteration
- `search` (test/toccata/string_search/string_search.odin 97) — **not proved** — maybe 'invariant forall j in 0..<i :: j <= n - m ==> !matches(pat, text, j)' isn't kept by an iteration

### `test/toccata/subsequence`

- `aux` (test/toccata/subsequence/subsequence.odin 23) — **not proved** — maybe the return breaks 'ensures result == subseq(v, u, i, j)'
- `is_subsequence` (test/toccata/subsequence/subsequence.odin 32) — **not proved** — without aux

### `test/toccata/sudoku`

- `more_is_valid` (test/toccata/sudoku/sudoku.odin 155) — **not proved** — search budget exhausted — what it says isn't always true
- `solve_from` (test/toccata/sudoku/sudoku.odin 176) — **not proved** — without more_is_valid
- `solve` (test/toccata/sudoku/sudoku.odin 204) — **not proved** — without solve_from
- `check_then_solve` (test/toccata/sudoku/sudoku.odin 231) — **not proved** — without solve

### `test/toccata/sumrange`

- `query` (test/toccata/sumrange/sumrange.odin 33) — **not proved** — maybe 'invariant s == sum(a, i, k)' isn't kept by an iteration
- `create` (test/toccata/sumrange/sumrange.odin 49) — **not proved** — maybe 'invariant forall k in 0..<i :: s[k] == sum(a, 0, k)' isn't kept by an iteration
- `query_cumulative` (test/toccata/sumrange/sumrange.odin 66) — **not proved** — maybe the return breaks 'ensures result == sum(a, i, j)'
- `update` (test/toccata/sumrange/sumrange.odin 77) — **not proved** — maybe 'invariant forall k in 0..<j :: c[k] == sum(a, 0, k)' doesn't hold before the loop

### `test/toccata/symbolic`

- `explore` (test/toccata/symbolic/symbolic.odin 551) — **not proved** — search budget exhausted — the return breaks 'ensures is_right(result, s, limit, limit, false, c)'
- `explore_all` (test/toccata/symbolic/symbolic.odin 591) — **not proved** — without explore
- `explore_loop` (test/toccata/symbolic/symbolic.odin 604) — **not proved** — search budget exhausted — the 'assert is_right(results, s1, limit, left, true, c)' fails
- `explore_loop_all` (test/toccata/symbolic/symbolic.odin 629) — **not proved** — without explore_loop

### `test/toccata/there_and_back_again`

- `convolution_rec` (test/toccata/there_and_back_again/there_and_back_again.odin 40) — **not proved** — maybe the return breaks 'ensures result == pairs(x, take(y, length(x)))'
- `convolution` (test/toccata/there_and_back_again/there_and_back_again.odin 54) — **not proved** — maybe the return breaks 'ensures result == pairs(x, y)'

### `test/toccata/topological_sorting`

- `dfs` (test/toccata/topological_sorting/topological_sorting.odin 44) — **not proved** — search budget exhausted — the call of dfs breaks its 'requires is_inv(edges, m, next)'
- `topological_sort` (test/toccata/topological_sorting/topological_sorting.odin 67) — **not proved** — 'invariant partial_sort(len(m), edges, m)' doesn't hold before the loop

### `test/toccata/tortoise_and_hare`

- `first_meeting_index` (test/toccata/tortoise_and_hare/tortoise_and_hare.odin 25) — **not proved** — maybe 'invariant n <= len(next) + 1' isn't kept by an iteration
- `tortoise_and_hare` (test/toccata/tortoise_and_hare/tortoise_and_hare.odin 49) — **not proved** — maybe 'invariant i <= len(next)' isn't kept by an iteration

### `test/toccata/tower_of_hanoi`

- `hanoi_rec` (test/toccata/tower_of_hanoi/tower_of_hanoi.odin 55) — **not proved** — search budget exhausted — the call of move breaks its 'requires sorted_rod(a.rod)'
- `tower_of_hanoi` (test/toccata/tower_of_hanoi/tower_of_hanoi.odin 71) — **not proved** — search budget exhausted — 'invariant 0 <= n' isn't kept by an iteration

### `test/toccata/toy_compiler`

- `soundness_gen` (test/toccata/toy_compiler/toy_compiler.odin 85) — **not proved** — search budget exhausted — what it says isn't always true
- `soundness` (test/toccata/toy_compiler/toy_compiler.odin 91) — **not proved** — search budget exhausted — what it says isn't always true
- `run` (test/toccata/toy_compiler/toy_compiler.odin 122) — **not proved** — maybe a pointer is nil at its field 'value'

### `test/toccata/tree_of_array`

- `tree_of_array_aux` (test/toccata/tree_of_array/tree_of_array.odin 34) — **not proved** — search budget exhausted — the return breaks 'ensures inorder_is(result, a, lo)'
- `tree_of_array` (test/toccata/tree_of_array/tree_of_array.odin 46) — **not proved** — without tree_of_array_aux

### `test/toccata/unraveling_a_card_trick`

- `shuffle_stacks` (test/toccata/unraveling_a_card_trick/unraveling_a_card_trick.odin 56) — **not proved** — maybe the return breaks 'ensures shuffle(rev(a, nil), rev(b, nil), result)'
- `card_trick` (test/toccata/unraveling_a_card_trick/unraveling_a_card_trick.odin 76) — **not proved** — maybe the return breaks 'ensures length(result) == n * m'

### `test/toccata/vacid_0_red_black_trees`

- `lt_left` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 90) — **not proved** — maybe what it says isn't always true
- `lt_right` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 91) — **not proved** — maybe what it says isn't always true
- `gt_left` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 92) — **not proved** — maybe what it says isn't always true
- `gt_right` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 93) — **not proved** — maybe what it says isn't always true
- `lbalance` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 116) — **not proved** — maybe the return breaks 'ensures bst(result)'
- `rbalance` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 136) — **not proved** — maybe the return breaks 'ensures bst(result)'
- `insert` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 172) — **not proved** — without lbalance, rbalance
- `add` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 190) — **not proved** — maybe the return breaks 'ensures exists n: Zahl :: rbtree(n, result)'
- `replace` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 209) — **not proved** — without add
- `remove` (test/toccata/vacid_0_red_black_trees/vacid_0_red_black_trees.odin 227) — **not proved** — without replace

### `test/toccata/verifythis_2015_dancing_links`

- `put_back` (test/toccata/verifythis_2015_dancing_links/verifythis_2015_dancing_links.odin 72) — **not proved** — search budget exhausted — the return breaks 'ensures is_list_cons(prev, next, i, s)'

### `test/toccata/verifythis_2015_parallel_gcd`

- `gcd_sub` (test/toccata/verifythis_2015_parallel_gcd/verifythis_2015_parallel_gcd.odin 19) — **not proved** — maybe what it says isn't always true
- `gcd_sym` (test/toccata/verifythis_2015_parallel_gcd/verifythis_2015_parallel_gcd.odin 20) — **not proved** — maybe what it says isn't always true
- `parallel_gcd` (test/toccata/verifythis_2015_parallel_gcd/verifythis_2015_parallel_gcd.odin 25) — **not proved** — search budget exhausted — 'invariant gcd(a, b) == gcd(a0, b0)' isn't kept by an iteration

### `test/toccata/verifythis_2016_matrix_multiplication`

- `matrix_multiply` (test/toccata/verifythis_2016_matrix_multiplication/verifythis_2016_matrix_multiplication.odin 35) — **not proved** — search budget exhausted — 'invariant forall q in 0..<n :: c[i * n + q] == dot(a, b, n, i, q, k)' doesn't hold before the loop

### `test/toccata/verifythis_2016_tree_traversal`

- `mark_tree` (test/toccata/verifythis_2016_tree_traversal/verifythis_2016_tree_traversal.odin 149) — **not proved** — maybe the return breaks 'ensures is_tree(left, right, parent, s, root, -1)'
- `in_order` (test/toccata/verifythis_2016_tree_traversal/verifythis_2016_tree_traversal.odin 169) — **not proved** — maybe 'invariant forall i in 0..<remaining(x, stack) :: nth_remaining(value, x, stack, i) == nth_in_order(value, s, n + i)' isn't kept by an iteration

### `test/toccata/verifythis_2017_maximum_sum_submatrix`

- `maximum_submatrix` (test/toccata/verifythis_2017_maximum_sum_submatrix/verifythis_2017_maximum_sum_submatrix.odin 70) — **not proved** — search budget exhausted — 'invariant forall j in 0..<len(a) :: a[j] == sum_col(m, cols, j, rl, rh - 1)' doesn't hold before the loop

### `test/toccata/verifythis_2017_odd_even_sort_rearranging`

- `odd_even_sort` (test/toccata/verifythis_2017_odd_even_sort_rearranging/verifythis_2017_odd_even_sort_rearranging.odin 53) — **not proved** — maybe 'invariant !ok || is_sorted(a)' isn't kept by an iteration

### `test/toccata/verifythis_2017_odd_even_transposition_sort`

- `odd_even_transposition_sort` (test/toccata/verifythis_2017_odd_even_transposition_sort/verifythis_2017_odd_even_transposition_sort.odin 25) — **not proved** — search budget exhausted — 'invariant odd_sorted(a, i)' isn't kept by an iteration

### `test/toccata/verifythis_2017_pair_insertion_sort`

- `pair_insertion_sort` (test/toccata/verifythis_2017_pair_insertion_sort/verifythis_2017_pair_insertion_sort.odin 11) — **not proved** — search budget exhausted — 'invariant is_sorted(a, 0, i)' isn't kept by an iteration

### `test/toccata/verifythis_2017_tree_buffer`

- `get` (test/toccata/verifythis_2017_tree_buffer/verifythis_2017_tree_buffer.odin 103) — **not proved** — maybe the return breaks 'ensures result == get_l(b)'
- `cat_add` (test/toccata/verifythis_2017_tree_buffer/verifythis_2017_tree_buffer.odin 117) — **not proved** — maybe the return breaks 'ensures cat_ok(result.ch, result.xs_len, result.xs, result.ys, result.b)'
- `cat_get` (test/toccata/verifythis_2017_tree_buffer/verifythis_2017_tree_buffer.odin 126) — **not proved** — maybe the return breaks 'ensures result == get_l(c.b)'
- `rt_get` (test/toccata/verifythis_2017_tree_buffer/verifythis_2017_tree_buffer.odin 145) — **not proved** — search budget exhausted — the return breaks 'ensures result == take_l(ch, join_l(xs, ys))'
- `rt_add_full` (test/toccata/verifythis_2017_tree_buffer/verifythis_2017_tree_buffer.odin 175) — **not proved** — maybe the return breaks 'ensures rt_ok(c.ch, c.xs_len, c.xs, c.ys, c.b)'

### `test/toccata/verifythis_2018_array_based_queuing_lock_2`

- `acquire` (test/toccata/verifythis_2018_array_based_queuing_lock_2/verifythis_2018_array_based_queuing_lock_2.odin 94) — **not proved** — maybe the return breaks 'ensures r.count == old(r.count) + 1'
- `release` (test/toccata/verifythis_2018_array_based_queuing_lock_2/verifythis_2018_array_based_queuing_lock_2.odin 103) — **not proved** — maybe the return breaks 'ensures r.count == old(r.count) - 1'

### `test/toccata/verifythis_2018_le_rouge_et_le_noir_1`

- `tilings` (test/toccata/verifythis_2018_le_rouge_et_le_noir_1/verifythis_2018_le_rouge_et_le_noir_1.odin 32) — **not proved** — maybe 'invariant count[i] == colorings(i - 1) + parts(i, k - 1)' isn't kept by an iteration

### `test/toccata/verifythis_2018_le_rouge_et_le_noir_2`

- `tilings` (test/toccata/verifythis_2018_le_rouge_et_le_noir_2/verifythis_2018_le_rouge_et_le_noir_2.odin 54) — **not proved** — search budget exhausted — the call of cmap breaks its 'requires i.card >= 0'

### `test/toccata/verifythis_2018_mind_the_gap_1`

- `growth` (test/toccata/verifythis_2018_mind_the_gap_1/verifythis_2018_mind_the_gap_1.odin 66) — **not proved** — maybe a pointer is nil at its field 'growth'
- `grow` (test/toccata/verifythis_2018_mind_the_gap_1/verifythis_2018_mind_the_gap_1.odin 73) — **wrong** — it stops here, make received a negative length or capacity
- `insert_growing` (test/toccata/verifythis_2018_mind_the_gap_1/verifythis_2018_mind_the_gap_1.odin 99) — **not proved** — without grow

### `test/toccata/verifythis_2018_register_allocation`

- `rem` (test/toccata/verifythis_2018_register_allocation/verifythis_2018_register_allocation.odin 40) — **not proved** — search budget exhausted — an index of 'g' is out of bounds
- `irc` (test/toccata/verifythis_2018_register_allocation/verifythis_2018_register_allocation.odin 133) — **not proved** — maybe an index of 'g' is out of bounds

### `test/toccata/verifythis_2019_cartesian_trees`

- `smaller_left` (test/toccata/verifythis_2019_cartesian_trees/verifythis_2019_cartesian_trees.odin 24) — **not proved** — search budget exhausted — the return breaks 'ensures forall x in 0..<len(s), z in result[x] + 1..<x :: s[z] >= s[x]'
- `smaller_right` (test/toccata/verifythis_2019_cartesian_trees/verifythis_2019_cartesian_trees.odin 67) — **not proved** — search budget exhausted — an index of 's' is out of bounds
- `construct_dirs` (test/toccata/verifythis_2019_cartesian_trees/verifythis_2019_cartesian_trees.odin 101) — **not proved** — maybe an index of 'dleft' is out of bounds

### `test/toccata/verifythis_2019_ghc_sort`

- `merge_pair` (test/toccata/verifythis_2019_ghc_sort/verifythis_2019_ghc_sort.odin 107) — **not verified** — writing 'dstart', which may overlap 'dst', without 'requires is_disjoint(dstart, dst)' isn't supported
- `ghc_sort` (test/toccata/verifythis_2019_ghc_sort/verifythis_2019_ghc_sort.odin 175) — **not proved** — maybe 'invariant 0 < count' doesn't hold before the loop

### `test/toccata/verifythis_2021_dll_to_bst`

- `size_alt` (test/toccata/verifythis_2021_dll_to_bst/verifythis_2021_dll_to_bst.odin 22) — **not proved** — maybe an index of 'next' is out of bounds
- `size` (test/toccata/verifythis_2021_dll_to_bst/verifythis_2021_dll_to_bst.odin 38) — **not proved** — maybe the return breaks 'ensures 0 <= result'

### `test/toccata/verifythis_2021_lexicographic_permutations_1`

- `next` (test/toccata/verifythis_2021_lexicographic_permutations_1/verifythis_2021_lexicographic_permutations_1.odin 45) — **not proved** — search budget exhausted — the return breaks 'ensures result ==> lt(old(a), a)'
- `sort` (test/toccata/verifythis_2021_lexicographic_permutations_1/verifythis_2021_lexicographic_permutations_1.odin 82) — **not proved** — maybe the return breaks 'ensures is_sorted(a)'

### `test/toccata/verifythis_2021_shearsort`

- `sort_slice` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 45) — **not proved** — maybe 'invariant forall i1 in 0..<i, k in i1..<i :: a[i1] <= a[k]' isn't kept by an iteration
- `sort_row` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 76) — **not proved** — search budget exhausted — an index of 'm' is out of bounds
- `sort_column` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 117) — **not proved** — search budget exhausted — an index of 'm' is out of bounds
- `transpose` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 141) — **not proved** — search budget exhausted — 'invariant forall j in l..<n :: m[k * n + j] == old(m[k * n + j]) && m[j * n + k] == old(m[j * n + k])' doesn't hold before the loop
- `sort_all_rows` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 165) — **not proved** — search budget exhausted — 'invariant forall i in 0..<tid :: row_sorted(m, n, i, i % 2 == 0)' isn't kept by an iteration
- `sort_all_columns` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 181) — **not proved** — search budget exhausted — 'invariant forall j in 0..<tid :: column_sorted(m, n, n, j)' isn't kept by an iteration
- `shear_sort` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 198) — **not proved** — search budget exhausted — the return breaks 'ensures snake_order(m, n)'

### `test/toccata/verifythis_2021_shearsort_modified`

- `sort_slice` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 48) — **not proved** — search budget exhausted — 'invariant forall i1 in 0..<i, k in i1..<i :: a[i1] <= a[k]' isn't kept by an iteration
- `sort_row` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 79) — **not proved** — search budget exhausted — an index of 'm' is out of bounds
- `sort_column` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 121) — **not proved** — search budget exhausted — an index of 'm' is out of bounds
- `transpose` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 152) — **not proved** — search budget exhausted — 'invariant forall j in l..<n :: m[k * n + j] == old(m[k * n + j]) && m[j * n + k] == old(m[j * n + k])' doesn't hold before the loop
- `sort_all_rows` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 176) — **not proved** — search budget exhausted — 'invariant forall i in 0..<tid :: row_sorted(m, n, i, i % 2 == 0)' isn't kept by an iteration
- `sort_all_columns` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 193) — **not proved** — search budget exhausted — 'invariant forall j in 0..<tid :: column_sorted(m, n, n, j)' isn't kept by an iteration
- `shear_sort` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 216) — **not proved** — maybe an iteration makes nothing smaller

### `test/toccata/verifythis_2024_challenge0`

- `split` (test/toccata/verifythis_2024_challenge0/verifythis_2024_challenge0.odin 77) — **not proved** — maybe the call of split makes nothing smaller
- `delete` (test/toccata/verifythis_2024_challenge0/verifythis_2024_challenge0.odin 103) — **not proved** — without split
- `insert` (test/toccata/verifythis_2024_challenge0/verifythis_2024_challenge0.odin 152) — **not proved** — search budget exhausted — the call of concat breaks its 'requires rope_len(left) + rope_len(right) <= max(int)'
- `test_delete` (test/toccata/verifythis_2024_challenge0/verifythis_2024_challenge0.odin 163) — **not proved** — without delete
- `test_insert` (test/toccata/verifythis_2024_challenge0/verifythis_2024_challenge0.odin 173) — **not proved** — without insert

### `test/toccata/verifythis_2024_challenge1`

- `all_subsegments` (test/toccata/verifythis_2024_challenge1/verifythis_2024_challenge1.odin 53) — **not proved** — maybe what it says isn't always true
- `smart_array_copy_0` (test/toccata/verifythis_2024_challenge1/verifythis_2024_challenge1.odin 124) — **not proved** — search budget exhausted — 'invariant copy(src, dst, startj, i)' doesn't hold before the loop
- `smart_array_copy_0b` (test/toccata/verifythis_2024_challenge1/verifythis_2024_challenge1.odin 172) — **not proved** — search budget exhausted — the call of copy_chunk breaks its 'requires valid_chunk(src, ofss, size)'

### `test/toccata/verifythis_PrefixSumRec`

- `upsweep` (test/toccata/verifythis_PrefixSumRec/verifythis_PrefixSumRec.odin 49) — **wrong** — the return breaks 'ensures a[right] == sum_range(old(a), left - (right - left) + 1, right + 1)'
- `downsweep` (test/toccata/verifythis_PrefixSumRec/verifythis_PrefixSumRec.odin 71) — **wrong** — the call of downsweep breaks its 'requires a[right] == sum_range(a0, 0, left - (right - left) + 1)'
- `compute_sums` (test/toccata/verifythis_PrefixSumRec/verifythis_PrefixSumRec.odin 88) — **wrong** — the return breaks 'ensures forall i in 0..<len(a) :: a[i] == sum_range(old(a), 0, i)'

### `test/toccata/verifythis_fm2012_LRS`

- `compare` (test/toccata/verifythis_fm2012_LRS/verifythis_fm2012_LRS.odin 95) — **not proved** — maybe the return breaks 'ensures result > 0 ==> lt(a, y, x)'
- `sort` (test/toccata/verifythis_fm2012_LRS/verifythis_fm2012_LRS.odin 125) — **not proved** — search budget exhausted — 'invariant sorted_sub(a, data, 0, j)' isn't kept by an iteration
- `create` (test/toccata/verifythis_fm2012_LRS/verifythis_fm2012_LRS.odin 166) — **not proved** — without sort
- `lrs` (test/toccata/verifythis_fm2012_LRS/verifythis_fm2012_LRS.odin 198) — **not proved** — search budget exhausted — the return breaks 'ensures is_longest_common_prefix(a, start, start2, length)'

### `test/toccata/verifythis_fm2012_treedel`

- `search_tree_delete_min` (test/toccata/verifythis_fm2012_treedel/verifythis_fm2012_treedel.odin 50) — **not verified** — assigning to 'left' of something other than a local struct isn't supported

### `test/toccata/vstte10_inverting`

- `inverting` (test/toccata/vstte10_inverting/vstte10_inverting.odin 22) — **not proved** — maybe the return breaks 'ensures injective(b, n)'
- `inverting2` (test/toccata/vstte10_inverting/vstte10_inverting.odin 36) — **not proved** — maybe the return breaks 'ensures injective(result, n)'

### `test/toccata/vstte10_max_sum`

- `max_sum` (test/toccata/vstte10_max_sum/vstte10_max_sum.odin 26) — **not proved** — search budget exhausted — 'invariant s == sum_of(a, 0, i)' isn't kept by an iteration

### `test/toccata/vstte10_queens`

- `count_bt_queens` (test/toccata/vstte10_queens/vstte10_queens.odin 84) — **not proved** — maybe the call of check_is_consistent breaks its 'requires forall k in 0..<pos + 1 :: 0 <= board[k] && board[k] < len(board)'
- `count_queens` (test/toccata/vstte10_queens/vstte10_queens.odin 101) — **not proved** — without count_bt_queens

### `test/toccata/warshall_algorithm`

- `transitive_closure` (test/toccata/warshall_algorithm/warshall_algorithm.odin 43) — **not proved** — search budget exhausted — an index of 't' is out of bounds

### `test/toccata/wrap_lines`

- `wrap_lines_plus` (test/toccata/wrap_lines/wrap_lines.odin 94) — **not proved** — search budget exhausted

### `test/two_sum.odin`

- `twoSum` (test/two_sum.odin 18) — **not proved** — search budget exhausted — 'invariant exists a in i..=j, b in i..=j :: a < b && v[a][0] + v[b][0] == target' isn't kept by an iteration

### `test/wrong`

<details><summary>Deliberately false contracts and their helpers</summary>

- `or_else_value_wrong` (test/wrong/control_flow/control_flow.odin 12) — **wrong** — the return breaks 'ensures result == (x + 1 if x > 0 else 7)'
- `or_return_flag_wrong` (test/wrong/control_flow/control_flow.odin 16) — **wrong** — the return breaks 'ensures result == (x < 0)'
- `or_return_pair_wrong` (test/wrong/control_flow/control_flow.odin 24) — **wrong** — the return breaks 'ensures ok == (x < 0)'
- `or_break_once_wrong` (test/wrong/control_flow/control_flow.odin 31) — **wrong** — the return breaks 'ensures result == (x + 1 if x > 0 else 7)'
- `or_continue_sum_wrong` (test/wrong/control_flow/control_flow.odin 42) — **wrong** — the return breaks 'ensures result == 0'
- `named_flag_wrong` (test/wrong/control_flow/control_flow.odin 53) — **wrong** — the return breaks 'ensures result == (x < 0)'
- `or_return_statement_wrong` (test/wrong/control_flow/control_flow.odin 64) — **wrong** — the return breaks 'ensures result == (x < 0)'
- `or_return_triple_wrong` (test/wrong/control_flow/control_flow.odin 78) — **wrong** — the return breaks 'ensures ok == (x < 0)'
- `stale_named_wrong` (test/wrong/control_flow/control_flow.odin 85) — **wrong** — the return breaks 'ensures !ok ==> value == 0'
- `by_reference_wrong` (test/wrong/control_flow/order.odin 15) — **not verified** — 'bump' changes one of its parameters, so its result needs a name first: value := bump(&x)
- `moved_away_wrong` (test/wrong/control_flow/order.odin 27) — **not verified** — writing to 'a[0]', when the call on the right side may move 'a' to other memory first, isn't supported
- `not_called_wrong` (test/wrong/control_flow/order.odin 34) — **not verified** — 'never_true' changes one of its parameters, so its result needs a name first: value := never_true(&x)
- `enum_else_wrong` (test/wrong/control_flow/status.odin 16) — **wrong** — the return breaks 'ensures result == (x + 1 if x > 0 else 7)'
- `enum_return_wrong` (test/wrong/control_flow/status.odin 20) — **wrong** — the return breaks 'ensures (status == .None) == (x < 0)'
- `union_else_wrong` (test/wrong/control_flow/status.odin 34) — **wrong** — the return breaks 'ensures result == (x + 1 if x > 0 else 7)'
- `union_return_wrong` (test/wrong/control_flow/status.odin 38) — **wrong** — the return breaks 'ensures (status == nil) == (x < 0)'
- `pointer_else_wrong` (test/wrong/control_flow/status.odin 54) — **wrong** — the return breaks 'ensures result == (x + 1 if x > 0 else 7)'
- `pointer_return_wrong` (test/wrong/control_flow/status.odin 59) — **wrong** — the return breaks 'ensures (status == nil) == (x < 0)'
- `ordered_wrong` (test/wrong/control_flow/status.odin 66) — **wrong** — the return breaks 'ensures ok == (x >= 0 || y >= 0)'
- `stale_read_wrong` (test/wrong/control_flow/status.odin 80) — **not verified** — 'mutate' changes one of its parameters, so its result needs a name first: value := mutate(&x)
- `smaller_wrong` (test/wrong/own_names/own_names.odin 18) — **wrong** — the return breaks 'ensures result <= b'
- `first_wrong` (test/wrong/own_names/own_names.odin 21) — **wrong** — the return breaks 'ensures result == a[0]'
- `length_wrong` (test/wrong/own_names/own_names.odin 24) — **wrong** — the return breaks 'ensures result > 0'
- `own_delete_wrong` (test/wrong/own_names/own_names.odin 32) — **not verified** — in delete — a loop in a procedure without clauses isn't supported
- `own_assert_wrong` (test/wrong/own_names/own_names.odin 38) — **wrong** — the return breaks 'ensures a[0] == 5'
- `shadow_wrong` (test/wrong/word_operations/words.odin 8) — **wrong** — the return breaks 'ensures result == 3'
- `global_wrong` (test/wrong/word_operations/words.odin 11) — **wrong** — the return breaks 'ensures result == 2'
- `negative_overflow_wrong` (test/wrong/word_operations/words.odin 15) — **wrong** — the return breaks 'ensures !result'
- `subtract_min_wrong` (test/wrong/word_operations/words.odin 22) — **wrong** — the return breaks 'ensures !result'
- `narrow_wrong` (test/wrong/word_operations/words.odin 29) — **wrong** — the return breaks 'ensures result == 0'
- `carry_wrong` (test/wrong/word_operations/words.odin 33) — **wrong** — the return breaks 'ensures !result'
- `unsigned_wrap_wrong` (test/wrong/word_operations/words.odin 40) — **wrong** — the return breaks 'ensures result > x'
- `mask_wrong` (test/wrong/word_operations/words.odin 44) — **wrong** — the return breaks 'ensures result == 0'
- `cast_shift_wrong` (test/wrong/word_operations/words.odin 49) — **wrong** — the return breaks 'ensures result == 0'
- `returned_shift_wrong` (test/wrong/word_operations/words.odin 52) — **wrong** — the return breaks 'ensures result == 0'
- `cast_mask_wrong` (test/wrong/word_operations/words.odin 55) — **wrong** — the return breaks 'ensures result == 0'
- `unequal_shifts_wrong` (test/wrong/word_operations/words.odin 57) — **wrong** — the return breaks 'ensures result == (x >> k) & mask'
- `signed_shift_wrong` (test/wrong/word_operations/words.odin 60) — **wrong** — the return breaks 'ensures result == (x >> k) & mask'
- `other_divisor_wrong` (test/wrong/word_operations/words.odin 64) — **wrong** — the return breaks 'ensures result < z'
- `product_high_wrong` (test/wrong/word_operations/words.odin 67) — **wrong** — the return breaks 'ensures result < 254'
- `signed_middle_wrong` (test/wrong/word_operations/words.odin 71) — **wrong** — the return breaks 'ensures result == u128(x)'
- `signed_product_overflows_wrong` (test/wrong/word_operations/words.odin 74) — **wrong** — the return breaks 'ensures result == (i16(x) * i16(y) <= -128 || i16(x) * i16(y) > 127)'
- `unsigned_product_overflows_wrong` (test/wrong/word_operations/words.odin 80) — **wrong** — the return breaks 'ensures result == (u16(x) * u16(y) >= 255)'
- `again_wrong` (test/wrong/together/together.odin-prover 6) — **wrong** — what it says isn't always true
- `again2_wrong` (test/wrong/together/together.odin-prover 7) — **wrong** — what it says isn't always true
- `down_wrong` (test/wrong/together/together.odin-prover 10) — **not proved** — without up_wrong
- `up_wrong` (test/wrong/together/together.odin-prover 11) — **wrong** — what it says isn't always true
- `short_wrong` (test/wrong/together/together.odin-prover 14) — **wrong** — what it says isn't always true
- `long_wrong` (test/wrong/together/together.odin-prover 15) — **wrong** — what it says isn't always true
- `below_wrong` (test/wrong/together/together.odin-prover 18) — **wrong** — what it says isn't always true
- `below2_wrong` (test/wrong/together/together.odin-prover 19) — **wrong** — what it says isn't always true
- `first_wrong` (test/wrong/together/together.odin-prover 22) — **wrong** — what it says isn't always true
- `second_wrong` (test/wrong/together/together.odin-prover 23) — **wrong** — what it says isn't always true
- `third_wrong` (test/wrong/together/together.odin-prover 24) — **wrong** — what it says isn't always true
- `even_wrong` (test/wrong/together/together.odin-prover 28) — **not proved** — without first_wrong, never_even_wrong, never_odd_wrong, odd_wrong
- `odd_wrong` (test/wrong/together/together.odin-prover 29) — **not proved** — without even_wrong, first_wrong, never_even_wrong, never_odd_wrong
- `never_even_wrong` (test/wrong/together/together.odin-prover 30) — **not proved** — without even_wrong, never_odd_wrong, odd_wrong
- `never_odd_wrong` (test/wrong/together/together.odin-prover 31) — **not proved** — without even_wrong, never_even_wrong, odd_wrong
- `same_wrong` (test/wrong/together/together.odin-prover 50) — **wrong** — what it says isn't always true
- `all_same_wrong` (test/wrong/together/together.odin-prover 51) — **wrong** — what it says isn't always true
- `same_wrong` (test/wrong/circles.odin 58) — **not proved** — without same1
- `down_wrong` (test/wrong/circles.odin 59) — **not proved** — without down
- `turn_wrong` (test/wrong/circles.odin 60) — **not proved** — without turn1
- `three_wrong` (test/wrong/circles.odin 61) — **not proved** — without three1
- `said_wrong` (test/wrong/circles.odin 62) — **not proved** — without said
- `swap_wrong` (test/wrong/circles.odin 63) — **not proved** — without swap1
- `typed1_wrong` (test/wrong/constants.odin 14) — **wrong** — the return breaks 'ensures result == 300'
- `typed2_wrong` (test/wrong/constants.odin 17) — **wrong** — the return breaks 'ensures result == 4_000_000_000'
- `typed3_wrong` (test/wrong/constants.odin 20) — **wrong** — the return breaks 'ensures result == 300'
- `typed4_wrong` (test/wrong/constants.odin 23) — **wrong** — the return breaks 'ensures result == 256'
- `big_wrong` (test/wrong/constants.odin 26) — **wrong** — the return breaks 'ensures result == 0'
- `one_wrong` (test/wrong/constants.odin 29) — **wrong** — the return breaks 'ensures result > 0'
- `power_wrong` (test/wrong/constants.odin 32) — **wrong** — the return breaks 'ensures result >= 1'
- `half_wrong` (test/wrong/constants.odin 35) — **wrong** — the return breaks 'ensures !result'
- `rune_wraps_wrong` (test/wrong/constants.odin 38) — **wrong** — the return breaks 'ensures result == 122 + 4_294_967_296'
- `one_bit_wrong` (test/wrong/constants.odin 41) — **wrong** — the return breaks 'ensures result != 0'
- `shifted_right_wrong` (test/wrong/constants.odin 44) — **wrong** — the return breaks 'ensures result == -1'
- `shifted_right2_wrong` (test/wrong/constants.odin 47) — **wrong** — the return breaks 'ensures result == 256'
- `rune_default_wrong` (test/wrong/constants.odin 52) — **not proved** — maybe the return breaks 'ensures result == 2147483697'
- `number_of_kind_wrong` (test/wrong/enums_and_literals.odin 9) — **wrong** — the return breaks 'ensures result == 0 || result == 1'
- `number_from_five_wrong` (test/wrong/enums_and_literals.odin 12) — **wrong** — the return breaks 'ensures result == 0 || result == 1'
- `number_of_member_wrong` (test/wrong/enums_and_literals.odin 15) — **wrong** — the return breaks 'ensures result == 0'
- `kind_with_number_wrong` (test/wrong/enums_and_literals.odin 20) — **wrong** — it stops here, there is no member with this number
- `thousand_wrong` (test/wrong/enums_and_literals.odin 23) — **wrong** — the return breaks 'ensures result'
- `thousand_constant_wrong` (test/wrong/enums_and_literals.odin 26) — **wrong** — the return breaks 'ensures result'
- `named_thousand_wrong` (test/wrong/enums_and_literals.odin 30) — **wrong** — the return breaks 'ensures result'
- `halves_wrong` (test/wrong/enums_and_literals.odin 33) — **wrong** — the return breaks 'ensures result'
- `one_more_wrong` (test/wrong/floats.odin 6) — **wrong** — what it says isn't always true
- `there_and_back_wrong` (test/wrong/floats.odin 7) — **wrong** — what it says isn't always true
- `written_number_wrong` (test/wrong/floats.odin 8) — **wrong** — what it says isn't always true
- `eighth_wrong` (test/wrong/floats.odin 9) — **wrong** — what it says isn't always true
- `tenths_wrong` (test/wrong/floats.odin 13) — **wrong** — the return breaks 'ensures result == 0.3'
- `divided_wrong` (test/wrong/floats.odin 16) — **not proved** — without down_wrong
- `sum_of_tenths_wrong` (test/wrong/floats.odin 19) — **wrong** — the return breaks 'ensures result == f64(n) / 10'
- `fourth_power_wrong` (test/wrong/floats.odin 26) — **not proved** — without down_wrong
- `elements_wrong` (test/wrong/foralls.odin 7) — **wrong** — the return breaks 'ensures forall v: int :: (exists i in 0..<len(a) :: a[i] == v) ==> v > 0'
- `twice_wrong` (test/wrong/foralls.odin 14) — **wrong** — the return breaks 'ensures forall v: int :: (exists i, j in 0..<len(a) :: i != j && a[i] == v && a[j] == v) ==> v == 0'
- `neighbours_wrong` (test/wrong/foralls.odin 23) — **wrong** — the return breaks 'ensures forall v: int :: (exists i in 0..<len(a), j in 0..<len(b) :: a[i] == v && b[j] == v + 1) ==> v < 0'
- `all_values_wrong` (test/wrong/foralls.odin 26) — **wrong** — the return breaks 'ensures forall v: int :: (exists i in 0..<len(a) :: a[i] == v) || v < 0'
- `large_value_wrong` (test/wrong/foralls.odin 29) — **wrong** — the return breaks 'ensures forall v: int :: !(exists i in 0..<len(a) :: a[i] == v && v > 5)'
- `last_place_wrong` (test/wrong/foralls.odin 32) — **wrong** — the return breaks 'ensures forall i in 0..=len(a) :: (0 if i < len(a) else 1) == 0'
- `before_last_wrong` (test/wrong/foralls.odin 38) — **wrong** — the return breaks 'ensures forall i in 0..<len(a) :: (1 if i < len(a) - 1 else 0) == 1'
- `from_below_wrong` (test/wrong/foralls.odin 41) — **wrong** — the return breaks 'ensures forall i in -1..<len(a) :: (0 if i >= 0 else 1) == 0'
- `inside_wrong` (test/wrong/foralls.odin 44) — **wrong** — the return breaks 'ensures forall i in 0..<len(a) :: forall j in i..<len(a) :: (0 if j > i else 1) == 0'
- `in_same_place_wrong` (test/wrong/foralls.odin 50) — **wrong** — the return breaks 'ensures forall i, j in 0..<len(a) :: i <= j ==> (0 if i < j else 1) == 0'
- `unlimited_wrong` (test/wrong/foralls.odin 53) — **wrong** — the return breaks 'ensures forall i in 0..<len(a), j: int :: (0 if j < len(a) else 1) == 0'
- `largest_wrong` (test/wrong/foralls.odin 56) — **wrong** — the return breaks 'ensures forall i: int :: i < n ==> (0 if i < n + 1 else 1) == 0'
- `one_more_wrong` (test/wrong/foralls.odin 63) — **wrong** — the return breaks 'ensures forall i: int :: i < n + 1 ==> (0 if i < n else 1) == 0'
- `other_side_wrong` (test/wrong/foralls.odin 66) — **wrong** — the return breaks 'ensures forall i: int :: i < n || (0 if i < n else 1) == 0'
- `somewhere_wrong` (test/wrong/foralls.odin 72) — **wrong** — the return breaks 'ensures exists i in 0..<len(a) :: (0 if i < len(a) else 1) == 0'
- `size_wrong` (test/wrong/foralls.odin 79) — **wrong** — the return breaks 'ensures forall i in 0..<len(a) :: (a[i] if a[i] > 0 else -a[i]) > 0'
- `large_wrong` (test/wrong/generic.odin 6) — **not proved** — maybe what it says isn't always true
- `first_wrong` (test/wrong/generic.odin 7) — **not proved** — maybe what it says isn't always true
- `long_wrong` (test/wrong/generic.odin 8) — **not proved** — maybe what it says isn't always true
- `other_wrong` (test/wrong/generic.odin 18) — **wrong** — the return breaks 'ensures result == second_of(p)'
- `same_wrong` (test/wrong/generic.odin 21) — **wrong** — the return breaks 'ensures is_first(p, second_of(p))'
- `crossed_wrong` (test/wrong/generic.odin 24) — **wrong** — the return breaks 'ensures is_first(p, second_of(q))'
- `turned_wrong` (test/wrong/generic.odin 30) — **wrong** — the return breaks 'ensures second_of(result) == second_of(p)'
- `circle_wrong` (test/wrong/inductions.odin 6) — **wrong** — what it says isn't always true
- `circle2_wrong` (test/wrong/inductions.odin 7) — **wrong** — what it says isn't always true
- `three_wrong` (test/wrong/inductions.odin 8) — **wrong** — what it says isn't always true
- `halves_wrong` (test/wrong/inductions.odin 12) — **wrong** — what it says isn't always true
- `halves2_wrong` (test/wrong/inductions.odin 13) — **wrong** — what it says isn't always true
- `with_pred_wrong` (test/wrong/inductions.odin 14) — **not proved** — without down_wrong
- `chains_wrong` (test/wrong/inductions.odin 18) — **not proved** — without down_wrong
- `chain_and_number_wrong` (test/wrong/inductions.odin 19) — **not proved** — without down_wrong
- `swapped2_wrong` (test/wrong/inductions.odin 22) — **not proved** — without same_wrong
- `swapped3_wrong` (test/wrong/inductions.odin 23) — **not proved** — without same_wrong
- `at_both_wrong` (test/wrong/inductions.odin 25) — **wrong** — what it says isn't always true
- `sums_wrong` (test/wrong/inductions.odin 27) — **not proved** — without same_wrong
- `sums2_wrong` (test/wrong/inductions.odin 28) — **not proved** — without same_wrong
- `sum_of_naturals_wrong` (test/wrong/int_results.odin 10) — **not proved** — without same_wrong
- `the_same_sum_wrong` (test/wrong/int_results.odin 11) — **not proved** — without down_wrong
- `exact_sum_fits_wrong` (test/wrong/int_results.odin 12) — **not proved** — without same_wrong
- `next_is_larger_wrong` (test/wrong/int_results.odin 15) — **not proved** — maybe what it says isn't always true
- `fits_again_wrong` (test/wrong/int_results.odin 17) — **not proved** — maybe what it says isn't always true
- `fits_in_byte_wrong` (test/wrong/int_results.odin 19) — **not proved** — maybe what it says isn't always true
- `byte_grows_wrong` (test/wrong/int_results.odin 21) — **not proved** — maybe what it says isn't always true
- `twice_half_wrong` (test/wrong/int_results.odin 23) — **not proved** — maybe what it says isn't always true
- `overflowing_sum_wrong` (test/wrong/int_results.odin 27) — **not proved** — without down_wrong
- `positive_sum_wrong` (test/wrong/int_results.odin 34) — **not proved** — without down_wrong
- `sum_divides_wrong` (test/wrong/loops.odin 6) — **not proved** — without down_wrong
- `double_divides_wrong` (test/wrong/loops.odin 7) — **not proved** — without down_wrong
- `product_divides_wrong` (test/wrong/loops.odin 8) — **not proved** — without down_wrong
- `half_wrong` (test/wrong/loops.odin 9) — **wrong** — what it says isn't always true
- `both_wrong` (test/wrong/loops.odin 10) — **not proved** — without down_wrong
- `combination_wrong` (test/wrong/loops.odin 11) — **not proved** — without down_wrong
- `swapped_wrong` (test/wrong/loops.odin 12) — **not proved** — without same_wrong
- `count_wrong` (test/wrong/loops.odin 13) — **not proved** — without same_wrong
- `near_wrong` (test/wrong/loops.odin 16) — **wrong** — what it says isn't always true
- `near2_wrong` (test/wrong/loops.odin 17) — **not proved** — maybe what it says isn't always true
- `near3_wrong` (test/wrong/loops.odin 18) — **not proved** — maybe what it says isn't always true
- `near4_wrong` (test/wrong/loops.odin 19) — **wrong** — what it says isn't always true
- `counter_wrong` (test/wrong/loops.odin 24) — **wrong** — the return breaks 'ensures a[0] == 0'
- `shadow_wrong` (test/wrong/loops.odin 28) — **wrong** — the return breaks 'ensures a[0] == 0'
- `step_wrong` (test/wrong/loops.odin 39) — **wrong** — the return breaks 'ensures a[0] == 0'
- `same_place_wrong` (test/wrong/loops.odin 49) — **wrong** — the return breaks 'ensures a[2] == 0'
- `all_of_them_wrong` (test/wrong/loops.odin 53) — **wrong** — the return breaks 'ensures a[1] == 0'
- `call_wrong` (test/wrong/loops.odin 62) — **wrong** — the return breaks 'ensures a[1] == 0'
- `outer_wrong` (test/wrong/loops.odin 74) — **wrong** — the return breaks 'ensures result[0] == 0'
- `rest_wrong` (test/wrong/loops.odin 82) — **wrong** — the return breaks 'ensures result == u'
- `early_wrong` (test/wrong/loops.odin 90) — **wrong** — the return breaks 'ensures result == n'
- `swap_wrong` (test/wrong/loops.odin 96) — **not proved** — without down_wrong
- `is_same_wrong` (test/wrong/loops.odin 100) — **wrong** — the return breaks 'ensures result ==> forall k in 0..<len(a) :: a[k] == b[k]'
- `old_in_requires_wrong` (test/wrong/old_in_requires.odin 10) — **not proved** — without down_wrong
- `max_literal_wrong` (test/wrong/operators.odin 8) — **wrong** — the return breaks 'ensures result == 256'
- `max_typed_wrong` (test/wrong/operators.odin 15) — **wrong** — the return breaks 'ensures result == 256'
- `min_literal_wrong` (test/wrong/operators.odin 22) — **wrong** — the return breaks 'ensures result == 256'
- `floor_wrong` (test/wrong/operators.odin 43) — **wrong** — it stops here, there is a division by zero
- `remainder_wrong` (test/wrong/operators.odin 46) — **wrong** — it stops here, there is a division by zero
- `literal_wrong` (test/wrong/operators.odin 49) — **wrong** — it stops here, there is a division by zero
- `typed_wrong` (test/wrong/operators.odin 52) — **wrong** — it stops here, there is a division by zero
- `clamp_wrong` (test/wrong/operators.odin 60) — **wrong** — it stops here, the lower limit of clamp is above the upper one
- `clamp2_wrong` (test/wrong/operators.odin 63) — **wrong** — it stops here, the lower limit of clamp is above the upper one
- `smallest_wrong` (test/wrong/operators.odin 66) — **wrong** — it stops here, the smallest number is divided by -1
- `in_place_wrong` (test/wrong/operators.odin 70) — **wrong** — it stops here, the smallest number is divided by -1
- `descent_wrong` (test/wrong/strings.odin 8) — **not proved** — without down_wrong
- `descent2_wrong` (test/wrong/strings.odin 9) — **not proved** — without down_wrong
- `empty_wrong` (test/wrong/strings.odin 12) — **not proved** — without down_wrong
- `empty2_wrong` (test/wrong/strings.odin 13) — **not proved** — without down_wrong
- `beyond_wrong` (test/wrong/strings.odin 14) — **not proved** — without down_wrong
- `length_wrong` (test/wrong/strings.odin 15) — **not proved** — without down_wrong
- `negative_wrong` (test/wrong/strings.odin 16) — **not proved** — without same_wrong
- `is_there` (test/wrong/strings.odin 35) — **not proved** — without down_wrong
- `none_is_less` (test/wrong/strings.odin 36) — **not proved** — without down_wrong
- `is_there_wrong` (test/wrong/strings.odin 38) — **not proved** — without down_wrong
- `none_is_less_wrong` (test/wrong/strings.odin 39) — **not proved** — without down_wrong
- `is_small_wrong` (test/wrong/strings.odin 40) — **not proved** — without down_wrong
- `minus_wrong` (test/wrong/wrong.odin 8) — **not proved** — without same_wrong
- `inside_wrong` (test/wrong/wrong.odin 10) — **not proved** — without same_wrong
- `inside2_wrong` (test/wrong/wrong.odin 11) — **not proved** — without same_wrong
- `inside3_wrong` (test/wrong/wrong.odin 12) — **not proved** — without same_wrong
- `inside4_wrong` (test/wrong/wrong.odin 13) — **not proved** — without same_wrong
- `part2_wrong` (test/wrong/wrong.odin 14) — **not proved** — without same_wrong
- `absurd_wrong` (test/wrong/wrong.odin 15) — **not proved** — without same_wrong
- `by_use_wrong` (test/wrong/wrong.odin 25) — **not proved** — without same_wrong
- `by_use2_wrong` (test/wrong/wrong.odin 26) — **not proved** — without same_wrong
- `by_use_s_wrong` (test/wrong/wrong.odin 27) — **not proved** — without same_wrong
- `by_pred_wrong` (test/wrong/wrong.odin 28) — **not proved** — without same_wrong
- `by_pred2_wrong` (test/wrong/wrong.odin 29) — **not proved** — without same_wrong
- `by_pred3_wrong` (test/wrong/wrong.odin 30) — **not proved** — without same_wrong
- `by_string_wrong` (test/wrong/wrong.odin 31) — **not proved** — without same_wrong
- `by_string2_wrong` (test/wrong/wrong.odin 32) — **not proved** — without same_wrong
- `by_forall_wrong` (test/wrong/wrong.odin 33) — **not proved** — without same_wrong
- `by_end_wrong` (test/wrong/wrong.odin 34) — **wrong** — what it says isn't always true
- `by_huge_wrong` (test/wrong/wrong.odin 35) — **wrong** — what it says isn't always true
- `by_beyond_wrong` (test/wrong/wrong.odin 36) — **wrong** — what it says isn't always true
- `by_low_wrong` (test/wrong/wrong.odin 37) — **not proved** — without same_wrong
- `by_low2_wrong` (test/wrong/wrong.odin 38) — **not proved** — without same_wrong
- `by_zahl_wrong` (test/wrong/wrong.odin 39) — **not proved** — without same_wrong
- `by_size_wrong` (test/wrong/wrong.odin 40) — **not proved** — without same_wrong
- `by_total_wrong` (test/wrong/wrong.odin 41) — **not proved** — without same_wrong
- `by_equal_wrong` (test/wrong/wrong.odin 42) — **not proved** — without same_wrong
- `by_equal2_wrong` (test/wrong/wrong.odin 43) — **not proved** — without same_wrong
- `untaken_wrong` (test/wrong/wrong.odin 52) — **not proved** — without same_wrong
- `untaken_s_wrong` (test/wrong/wrong.odin 53) — **not proved** — without down_wrong
- `untaken_nat_wrong` (test/wrong/wrong.odin 54) — **wrong** — what it says isn't always true
- `guarded_wrong` (test/wrong/wrong.odin 55) — **not proved** — without same_wrong
- `guarded2_wrong` (test/wrong/wrong.odin 56) — **not proved** — without same_wrong
- `use_nat_wrong` (test/wrong/wrong.odin 66) — **wrong** — what it says isn't always true
- `use_nat2_wrong` (test/wrong/wrong.odin 67) — **wrong** — what it says isn't always true
- `use_u8_wrong` (test/wrong/wrong.odin 68) — **wrong** — what it says isn't always true
- `pred_nat_wrong` (test/wrong/wrong.odin 69) — **wrong** — what it says isn't always true
- `pred_nat2_wrong` (test/wrong/wrong.odin 70) — **wrong** — what it says isn't always true
- `pred_nat3_wrong` (test/wrong/wrong.odin 71) — **wrong** — what it says isn't always true
- `chosen_wrong` (test/wrong/wrong.odin 72) — **wrong** — what it says isn't always true
- `ones_wrong` (test/wrong/wrong.odin 73) — **not proved** — without down_wrong
- `ones2_wrong` (test/wrong/wrong.odin 74) — **not proved** — maybe what it says isn't always true
- `exists_wrong` (test/wrong/wrong.odin 75) — **not proved** — maybe what it says isn't always true
- `forall_wrong` (test/wrong/wrong.odin 76) — **wrong** — what it says isn't always true
- `elements_wrong` (test/wrong/wrong.odin 77) — **wrong** — what it says isn't always true
- `proc_wrong` (test/wrong/wrong.odin 81) — **not proved** — without down_wrong
- `by_requires_wrong` (test/wrong/wrong.odin 87) — **not proved** — without down_wrong
- `branch_wrong` (test/wrong/wrong.odin 91) — **not proved** — without down_wrong
- `exact_wrong` (test/wrong/wrong.odin 99) — **not proved** — without down_wrong
- `in_branch_wrong` (test/wrong/wrong.odin 107) — **not proved** — without down_wrong
- `loop_wrong` (test/wrong/wrong.odin 117) — **not proved** — without down_wrong
- `string_branch_wrong` (test/wrong/wrong.odin 127) — **not proved** — without same_wrong
- `pop_wrong` (test/wrong/wrong.odin 136) — **wrong** — the return breaks 'ensures result >= 0'
- `append_wrong` (test/wrong/wrong.odin 147) — **not proved** — maybe the return breaks 'ensures result <= 100'
- `down_wrong` (test/wrong/wrong.odin 155) — **wrong** — the return breaks 'ensures result >= 0'
- `range_wrong` (test/wrong/wrong.odin 162) — **wrong** — the return breaks 'ensures result'
- `make_wrong` (test/wrong/wrong.odin 169) — **wrong** — the return breaks 'ensures result >= 0'
- `after_part_wrong` (test/wrong/wrong.odin 178) — **not proved** — without down_wrong
- `both_wrong` (test/wrong/wrong.odin 184) — **not proved** — without down_wrong
- `smallest_wrong` (test/wrong/wrong.odin 198) — **not proved** — without down_wrong
- `smallest2_wrong` (test/wrong/wrong.odin 202) — **not proved** — without down_wrong
- `smallest_text_wrong` (test/wrong/wrong.odin 206) — **not proved** — without down_wrong

</details>

Regenerate with `make verdicts`. For one folder use `python3 test/verdicts.py --only test/toccata/ropes`.
