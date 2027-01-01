# Verification results

2027-01-01 · 243 units · **2291 declared propositions**

1833 proved, 5 trusted, 2 supposed, 230 wrong, 205 not proved, 16 not verified.

Outside `test/wrong`, 1,775 of 1,851 declarations proved (95.89%). Of these, 20 assume termination. The rate excluding those proofs is 94.81%. The denominator includes 6 trusted or supposed declarations.

The table includes 9 inferred lemmas and 16 imported results for 2316 rows in total. Imports can appear in more than one unit.

34 proofs assume termination. A proof can also depend on trusted clauses, axioms or finite floats. Use the JSON notes for each proof to inspect its assumptions.

**Wrong** means that a run of the code breaks a promise. **Wrong clause** means that a run breaks an invariant or an assertion, and nothing that the procedure promises. **Not proved** means the search was inconclusive. **Not verified** means the verifier could not check the code or specification. Trusted and supposed statements are assumptions. Found lemmas are inferred.

Each unit ran with `-all -cache:refresh -jobs:4 -budget:20000 -timeout:240 -json`. Each search counts elapsed time summed across active solver attempts. The timeout covers the proof phase of a unit.

Prover SHA-256 `f0df814d4f20c2e37401609a983e7514d4c60c46949fffcd6ba66c7aa96eb21b`. Up to 2 units ran concurrently.

7 units seemed to have lost a proof, and ran once more alone. The better of both runs counts.

`test/advent`, `test/boldo`, `test/toccata/kleene_algebra`, `test/toccata/log_sum_exp`, `test/toccata/maximum_subarray`, `test/toccata/symbolic`, `test/toccata/vacid_0_binary_heaps`.

## Incomplete runs and reporting errors

None.

## Units

| Unit | Rows | Proved | Trusted or supposed | Found | Wrong | Not proved, or a wrong clause | Not verified | Seconds |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `test/advent` | 54 | 52 | 0 | 0 | 0 | 2 | 0 | 26.06 |
| `test/binary_search.odin` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.66 |
| `test/boldo` | 16 | 13 | 1 | 0 | 0 | 2 | 0 | 3.86 |
| `test/collections` | 10 | 10 | 0 | 0 | 0 | 0 | 0 | 0.47 |
| `test/constants` | 24 | 24 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/control_flow` | 34 | 34 | 0 | 0 | 0 | 0 | 0 | 0.19 |
| `test/dynamic_arrays` | 13 | 12 | 1 | 0 | 0 | 0 | 0 | 0.17 |
| `test/language` | 88 | 86 | 0 | 0 | 0 | 2 | 0 | 10.14 |
| `test/lists` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0.18 |
| `test/logicgallery` | 80 | 80 | 0 | 0 | 0 | 0 | 0 | 1.07 |
| `test/maps` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.14 |
| `test/max.odin` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.12 |
| `test/numbers` | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0.94 |
| `test/old_in_requires` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.33 |
| `test/outside` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.11 |
| `test/overview` | 21 | 21 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/places` | 33 | 33 | 0 | 0 | 0 | 0 | 0 | 0.18 |
| `test/primitive_recursion` | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 2.66 |
| `test/prover` | 39 | 38 | 1 | 0 | 0 | 0 | 0 | 5.16 |
| `test/quantum_game` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.14 |
| `test/reals` | 22 | 21 | 1 | 0 | 0 | 0 | 0 | 0.49 |
| `test/recursion` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0.29 |
| `test/resolution` | 39 | 39 | 0 | 0 | 0 | 0 | 0 | 1.33 |
| `test/selection_sort.odin` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.46 |
| `test/selection_sort_permut.odin` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.25 |
| `test/self_formalisation` | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0.70 |
| `test/test.odin` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.13 |
| `test/toccata/WP_revisited` | 6 | 5 | 1 | 0 | 0 | 0 | 0 | 0.51 |
| `test/toccata/add_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/algo63` | 3 | 2 | 1 | 0 | 0 | 0 | 0 | 0.98 |
| `test/toccata/algo64` | 5 | 4 | 1 | 0 | 0 | 0 | 0 | 1.23 |
| `test/toccata/algo65` | 4 | 3 | 1 | 0 | 0 | 0 | 0 | 1.23 |
| `test/toccata/all_distinct` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.23 |
| `test/toccata/alpha_beta` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.67 |
| `test/toccata/amortization` | 14 | 12 | 0 | 2 | 0 | 0 | 0 | 1.80 |
| `test/toccata/anagrammi` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.36 |
| `test/toccata/aqueue` | 12 | 5 | 0 | 7 | 0 | 0 | 0 | 1.89 |
| `test/toccata/arm` | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 1.17 |
| `test/toccata/array_max` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.35 |
| `test/toccata/array_most_frequent` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.14 |
| `test/toccata/array_of_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.34 |
| `test/toccata/assigning_meanings_to_programs` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.72 |
| `test/toccata/avl` | 21 | 21 | 0 | 0 | 0 | 0 | 0 | 7.35 |
| `test/toccata/balance` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 3.22 |
| `test/toccata/base64` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 4.34 |
| `test/toccata/bellman_ford` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 1.06 |
| `test/toccata/bfs` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 2.18 |
| `test/toccata/bignum` | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 1.33 |
| `test/toccata/binary_heaps` | 5 | 2 | 0 | 0 | 0 | 3 | 0 | 6.20 |
| `test/toccata/binary_multiplication` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 2.02 |
| `test/toccata/binary_search` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 1.51 |
| `test/toccata/binary_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.73 |
| `test/toccata/binary_sqrt` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.03 |
| `test/toccata/binomial` | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 4.84 |
| `test/toccata/binomial_heap` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 4.40 |
| `test/toccata/bit_fields` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 2.24 |
| `test/toccata/bitcount` | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 1.65 |
| `test/toccata/bitwalker` | 10 | 5 | 0 | 0 | 0 | 5 | 0 | 14.06 |
| `test/toccata/braun_trees` | 10 | 10 | 0 | 0 | 0 | 0 | 0 | 2.95 |
| `test/toccata/bresenham` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.47 |
| `test/toccata/bubble_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.16 |
| `test/toccata/checking_a_large_routine` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 3.94 |
| `test/toccata/coincidence_count` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 2.20 |
| `test/toccata/coincidence_count_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.23 |
| `test/toccata/colis` | 54 | 52 | 2 | 0 | 0 | 0 | 0 | 30.76 |
| `test/toccata/combinators` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.41 |
| `test/toccata/conjugate` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.58 |
| `test/toccata/counting_sort` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 1.24 |
| `test/toccata/cubic_root` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 1.16 |
| `test/toccata/cursor_examples` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 1.46 |
| `test/toccata/decrease1` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 1.29 |
| `test/toccata/defunctionalization` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0.28 |
| `test/toccata/dfa_example` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.16 |
| `test/toccata/dfs` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.39 |
| `test/toccata/dijkstra` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 3.41 |
| `test/toccata/disamb` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.54 |
| `test/toccata/division` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.18 |
| `test/toccata/double_wp` | 8 | 5 | 0 | 0 | 0 | 3 | 0 | 14.22 |
| `test/toccata/duplets` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.21 |
| `test/toccata/dyck` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/toccata/edit_distance` | 5 | 4 | 0 | 0 | 0 | 1 | 0 | 6.27 |
| `test/toccata/equality_up_to_spaces` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 1.70 |
| `test/toccata/esterel` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.67 |
| `test/toccata/euler001` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.41 |
| `test/toccata/euler002` | 13 | 13 | 0 | 0 | 0 | 0 | 0 | 1.57 |
| `test/toccata/euler011` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 1.94 |
| `test/toccata/euler_sieve` | 25 | 23 | 0 | 0 | 0 | 2 | 0 | 12.13 |
| `test/toccata/ewd673` | 2 | 1 | 1 | 0 | 0 | 0 | 0 | 0.15 |
| `test/toccata/f_puzzle` | 4 | 3 | 1 | 0 | 0 | 0 | 0 | 0.26 |
| `test/toccata/fact` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 3.68 |
| `test/toccata/fenwick` | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 5.44 |
| `test/toccata/fib_memo` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/fibonacci` | 16 | 16 | 0 | 0 | 0 | 0 | 0 | 6.75 |
| `test/toccata/fill` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.14 |
| `test/toccata/find` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.46 |
| `test/toccata/finite_tarski` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/toccata/flag` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 1.30 |
| `test/toccata/flag2` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.53 |
| `test/toccata/flexible_arrays` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.64 |
| `test/toccata/foveoos11_challenge1` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.19 |
| `test/toccata/foveoos11_challenge2` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.13 |
| `test/toccata/foveoos11_challenge3` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.24 |
| `test/toccata/gcd` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 2.07 |
| `test/toccata/gcd_bezout` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.19 |
| `test/toccata/generate_all_trees` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.61 |
| `test/toccata/gnome_sort` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 1.05 |
| `test/toccata/hash_table` | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 0.24 |
| `test/toccata/hoare` | 4 | 3 | 1 | 0 | 0 | 0 | 0 | 1.83 |
| `test/toccata/huffman_with_two_queues` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.34 |
| `test/toccata/i_cant_believe_it_can_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/induction` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.72 |
| `test/toccata/infinity_of_primes` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 30.70 |
| `test/toccata/insertion_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.35 |
| `test/toccata/insertion_sort_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.12 |
| `test/toccata/inverse_in_place` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 16.77 |
| `test/toccata/isqrt` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 1.17 |
| `test/toccata/isqrt_von_neumann` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 1.23 |
| `test/toccata/just_join` | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 1.31 |
| `test/toccata/kleene_algebra` | 25 | 23 | 0 | 0 | 0 | 2 | 0 | 30.68 |
| `test/toccata/kmp` | 6 | 4 | 0 | 0 | 0 | 2 | 0 | 12.55 |
| `test/toccata/knuth_prime_numbers` | 4 | 1 | 0 | 0 | 0 | 3 | 0 | 13.19 |
| `test/toccata/koda_ruskey` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.47 |
| `test/toccata/largest_prime_factor` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 7.87 |
| `test/toccata/leftist_heap` | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 0.59 |
| `test/toccata/linked_list_rev` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.18 |
| `test/toccata/list_removal` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.56 |
| `test/toccata/log_sum_exp` | 10 | 7 | 3 | 0 | 0 | 0 | 0 | 4.40 |
| `test/toccata/longest_increasing_subsequence` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.13 |
| `test/toccata/max_matrix` | 12 | 12 | 0 | 0 | 0 | 0 | 0 | 3.67 |
| `test/toccata/maximum_subarray` | 15 | 13 | 0 | 0 | 0 | 2 | 0 | 6.46 |
| `test/toccata/mccarthy` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.39 |
| `test/toccata/mergesort_array` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 2.66 |
| `test/toccata/mergesort_list` | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 1.23 |
| `test/toccata/mergesort_queue` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.61 |
| `test/toccata/mex` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 1.21 |
| `test/toccata/min_max` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.51 |
| `test/toccata/mjrty` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 1.72 |
| `test/toccata/muller` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.86 |
| `test/toccata/multiprecision` | 25 | 23 | 2 | 0 | 0 | 0 | 0 | 16.78 |
| `test/toccata/mutual_recursion` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.14 |
| `test/toccata/my_cosine` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/toccata/nistonacci` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/optimal_replay` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 5.66 |
| `test/toccata/pairing_heap` | 12 | 12 | 0 | 0 | 0 | 0 | 0 | 0.37 |
| `test/toccata/pairing_heap_bin` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0.52 |
| `test/toccata/pancake_sorting` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.22 |
| `test/toccata/path_resolution` | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 1.98 |
| `test/toccata/patience` | 5 | 4 | 0 | 0 | 0 | 1 | 0 | 3.24 |
| `test/toccata/pigeonhole` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/power` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 1.26 |
| `test/toccata/proper_cuts` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.13 |
| `test/toccata/queens` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 4.97 |
| `test/toccata/queens_bv` | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 10.34 |
| `test/toccata/queue_two_lists` | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.29 |
| `test/toccata/quicksort` | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 2.75 |
| `test/toccata/random_access_list` | 18 | 12 | 0 | 0 | 0 | 6 | 0 | 26.33 |
| `test/toccata/registers` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 2.83 |
| `test/toccata/relabel` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/remove_duplicate` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.30 |
| `test/toccata/remove_duplicate_hash` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.55 |
| `test/toccata/residual` | 9 | 6 | 0 | 0 | 0 | 3 | 0 | 3.60 |
| `test/toccata/resizable_array` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.21 |
| `test/toccata/rightmostbittrick` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 2.72 |
| `test/toccata/ring_buffer` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/ropes` | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0.96 |
| `test/toccata/same_fringe` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.33 |
| `test/toccata/schorr_waite` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.14 |
| `test/toccata/schorr_waite_via_recursion` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.14 |
| `test/toccata/schorr_waite_with_ghost_monitor` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.21 |
| `test/toccata/selection_sort` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.22 |
| `test/toccata/sf` | 12 | 11 | 0 | 0 | 0 | 1 | 0 | 8.79 |
| `test/toccata/sieve` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 16.41 |
| `test/toccata/skew_heaps` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 1.34 |
| `test/toccata/snapshotable_trees` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0.34 |
| `test/toccata/sorted_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/toccata/space_saving` | 4 | 3 | 0 | 0 | 0 | 1 | 0 | 11.07 |
| `test/toccata/split_string` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.18 |
| `test/toccata/sterbenz` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.12 |
| `test/toccata/string_hex_encoding` | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0.54 |
| `test/toccata/string_search` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 3.11 |
| `test/toccata/subsequence` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.15 |
| `test/toccata/sudoku` | 12 | 12 | 0 | 0 | 0 | 0 | 0 | 5.45 |
| `test/toccata/sudoku2` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.48 |
| `test/toccata/sumrange` | 10 | 10 | 0 | 0 | 0 | 0 | 0 | 0.66 |
| `test/toccata/symbolic` | 28 | 23 | 1 | 0 | 0 | 4 | 0 | 12.10 |
| `test/toccata/there_and_back_again` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.36 |
| `test/toccata/three_idem_ring` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 1.18 |
| `test/toccata/topological_sorting` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.40 |
| `test/toccata/tortoise_and_hare` | 3 | 1 | 0 | 0 | 0 | 2 | 0 | 13.78 |
| `test/toccata/tower_of_hanoi` | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0.22 |
| `test/toccata/toy_compiler` | 10 | 10 | 0 | 0 | 0 | 0 | 0 | 0.45 |
| `test/toccata/tree_height` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.42 |
| `test/toccata/tree_max` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.13 |
| `test/toccata/tree_of_array` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 2.56 |
| `test/toccata/tree_of_list` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.22 |
| `test/toccata/unraveling_a_card_trick` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/vacid_0_binary_heaps` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 1.21 |
| `test/toccata/vacid_0_build_maze` | 6 | 5 | 1 | 0 | 0 | 0 | 0 | 0.63 |
| `test/toccata/vacid_0_red_black_trees` | 26 | 26 | 0 | 0 | 0 | 0 | 0 | 1.31 |
| `test/toccata/vacid_0_sparse_array` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.23 |
| `test/toccata/verifythis_2015_dancing_links` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.24 |
| `test/toccata/verifythis_2015_parallel_gcd` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/toccata/verifythis_2015_relaxed_prefix` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.26 |
| `test/toccata/verifythis_2016_matrix_multiplication` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.35 |
| `test/toccata/verifythis_2016_tree_traversal` | 5 | 3 | 0 | 0 | 0 | 2 | 0 | 19.70 |
| `test/toccata/verifythis_2017_maximum_sum_submatrix` | 2 | 1 | 0 | 0 | 0 | 1 | 0 | 5.79 |
| `test/toccata/verifythis_2017_odd_even_sort_rearranging` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 2.23 |
| `test/toccata/verifythis_2017_odd_even_transposition_sort` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 2.12 |
| `test/toccata/verifythis_2017_pair_insertion_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.66 |
| `test/toccata/verifythis_2017_tree_buffer` | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0.32 |
| `test/toccata/verifythis_2018_array_based_queuing_lock_1` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.18 |
| `test/toccata/verifythis_2018_array_based_queuing_lock_2` | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/toccata/verifythis_2018_le_rouge_et_le_noir_1` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.28 |
| `test/toccata/verifythis_2018_le_rouge_et_le_noir_2` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.29 |
| `test/toccata/verifythis_2018_mind_the_gap_1` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.20 |
| `test/toccata/verifythis_2018_mind_the_gap_2` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.13 |
| `test/toccata/verifythis_2018_register_allocation` | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0.81 |
| `test/toccata/verifythis_2019_cartesian_trees` | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0.91 |
| `test/toccata/verifythis_2019_ghc_sort` | 6 | 5 | 0 | 0 | 0 | 1 | 0 | 25.15 |
| `test/toccata/verifythis_2021_dll_to_bst` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.17 |
| `test/toccata/verifythis_2021_lexicographic_permutations_1` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.33 |
| `test/toccata/verifythis_2021_lexicographic_permutations_2` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 1.09 |
| `test/toccata/verifythis_2021_shearsort` | 12 | 9 | 0 | 0 | 0 | 3 | 0 | 30.31 |
| `test/toccata/verifythis_2021_shearsort_modified` | 12 | 9 | 0 | 0 | 0 | 3 | 0 | 26.54 |
| `test/toccata/verifythis_2024_challenge0` | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 0.34 |
| `test/toccata/verifythis_2024_challenge1` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 2.29 |
| `test/toccata/verifythis_PrefixSumRec` | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.59 |
| `test/toccata/verifythis_fm2012_LRS` | 9 | 7 | 0 | 0 | 0 | 2 | 0 | 6.74 |
| `test/toccata/verifythis_fm2012_treedel` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.18 |
| `test/toccata/vstte10_inverting` | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.60 |
| `test/toccata/vstte10_max_sum` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.22 |
| `test/toccata/vstte10_queens` | 10 | 10 | 0 | 0 | 0 | 0 | 0 | 1.10 |
| `test/toccata/vstte10_search_list` | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0.27 |
| `test/toccata/vstte12_two_way_sort` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.14 |
| `test/toccata/warshall_algorithm` | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 5.23 |
| `test/toccata/white_and_black_balls` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.12 |
| `test/toccata/word_common_factor` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.36 |
| `test/toccata/wrap_lines` | 3 | 2 | 0 | 0 | 0 | 1 | 0 | 5.69 |
| `test/together` | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0.50 |
| `test/two_sum.odin` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.30 |
| `test/when` | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.10 |
| `test/why3` | 27 | 27 | 0 | 0 | 0 | 0 | 0 | 10.71 |
| `test/wrong` | 440 | 58 | 1 | 0 | 230 | 135 | 16 | 54.58 |

## Assumptions and conditional results

- `absolute` (test/boldo/average_c/average_c.odin 13) — **proved** — if no float is NaN or infinite
- `average` (test/boldo/average_c/average_c.odin 21) — **proved** — if no float is NaN or infinite
- `absolute` (test/boldo/average_s/average_s.odin 12) — **proved** — if no float is NaN or infinite
- `average` (test/boldo/average_s/average_s.odin 20) — **proved** — if no float is NaN or infinite
- `factors` (test/boldo/triangle/triangle.odin 24) — **proved** — if no float is NaN or infinite
- `triangle` (test/boldo/triangle/triangle.odin 32) — **proved** — trusting sqrt_f64
- `sorted` (test/dynamic_arrays/dynamic_arrays.odin 62) — **proved** — trusting sort
- `doubled` (test/numbers/enums_and_literals.odin 28) — **proved** — if no float is NaN or infinite
- `less_is_right` (test/primitive_recursion/primitive_recursion.odin 73) — **proved** — together with and_is_right, at_most_is_right, equal_is_right, if_else_is_right, or_is_right
- `at_most_is_right` (test/primitive_recursion/primitive_recursion.odin 74) — **proved** — together with and_is_right, equal_is_right, if_else_is_right, less_is_right, or_is_right
- `equal_is_right` (test/primitive_recursion/primitive_recursion.odin 75) — **proved** — together with and_is_right, at_most_is_right, if_else_is_right, less_is_right, or_is_right
- `and_is_right` (test/primitive_recursion/primitive_recursion.odin 87) — **proved** — together with at_most_is_right, equal_is_right, if_else_is_right, less_is_right, or_is_right
- `or_is_right` (test/primitive_recursion/primitive_recursion.odin 88) — **proved** — together with and_is_right, at_most_is_right, equal_is_right, if_else_is_right, less_is_right
- `if_else_is_right` (test/primitive_recursion/primitive_recursion.odin 93) — **proved** — together with and_is_right, at_most_is_right, equal_is_right, less_is_right, or_is_right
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
- `choice` (test/prover/prover.odin 91) — **supposed** — assumed by declaration
- `itself` (test/reals/only_numbers.odin 7) — **proved** — if no float is NaN or infinite
- `not_less` (test/reals/only_numbers.odin 14) — **proved** — if no float is NaN or infinite
- `used_for_any_float` (test/reals/only_numbers.odin 21) — **proved** — if no float is NaN or infinite
- `size_of` (test/reals/only_numbers.odin 34) — **proved** — if no float is NaN or infinite
- `echo` (test/reals/only_numbers.odin 66) — **proved** — if no float is NaN or infinite
- `add` (test/reals/reals.odin 17) — **proved** — if no float is NaN or infinite
- `multiply` (test/reals/reals.odin 25) — **proved** — if no float is NaN or infinite
- `total` (test/reals/reals.odin 54) — **proved** — if no float is NaN or infinite
- `root` (test/reals/reals.odin 86) — **proved** — if no float is NaN or infinite, trusting sqrt_f64
- `wp_is_sound` (test/toccata/WP_revisited/WP_revisited.odin 327) — **trusted** — without a proof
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
- `three_and_from_left` (test/toccata/colis/colis.odin 794) — **proved** — trusting run_builtin, split
- `three_and_from_right` (test/toccata/colis/colis.odin 802) — **proved** — trusting run_builtin, split
- `three_and_to_left` (test/toccata/colis/colis.odin 810) — **proved** — trusting run_builtin, split
- `three_and_to_right` (test/toccata/colis/colis.odin 820) — **proved** — trusting run_builtin, split
- `and_and` (test/toccata/colis/colis.odin 830) — **proved** — trusting run_builtin, split
- `three_or_stops` (test/toccata/colis/colis.odin 849) — **proved** — trusting run_builtin, split
- `three_or_goes_on` (test/toccata/colis/colis.odin 857) — **proved** — trusting run_builtin, split
- `three_or_from_left` (test/toccata/colis/colis.odin 865) — **proved** — trusting run_builtin, split
- `three_or_from_right` (test/toccata/colis/colis.odin 873) — **proved** — trusting run_builtin, split
- `three_or_to_left` (test/toccata/colis/colis.odin 881) — **proved** — trusting run_builtin, split
- `three_or_to_right` (test/toccata/colis/colis.odin 891) — **proved** — trusting run_builtin, split
- `or_or` (test/toccata/colis/colis.odin 901) — **proved** — trusting run_builtin, split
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
- `compile_condition` (test/toccata/double_wp/double_wp.odin 151) — **proved** — if no ensure stops it in compile_condition
- `s` (test/toccata/ewd673/ewd673.odin 11) — **proved** — trusting int_max
- `is_at_least` (test/toccata/f_puzzle/f_puzzle.1prover 16) — **proved** — relying on the axiom f_grows
- `is_monotonic` (test/toccata/f_puzzle/f_puzzle.1prover 18) — **proved** — relying on the axiom f_grows
- `f_is_n` (test/toccata/f_puzzle/f_puzzle.1prover 20) — **proved** — relying on the axiom f_grows
- `f_grows` (test/toccata/f_puzzle/f_puzzle.1prover 14) — **supposed** — assumed by declaration
- `partition` (test/toccata/hoare/hoare.odin 17) — **proved** — trusting int_range
- `quicksort` (test/toccata/hoare/hoare.odin 44) — **proved** — trusting int_range
- `find` (test/toccata/hoare/hoare.odin 58) — **proved** — trusting int_range
- `sum_of` (test/toccata/log_sum_exp/log_sum_exp.odin 33) — **proved** — if no float is NaN or infinite
- `sum_of_exp` (test/toccata/log_sum_exp/log_sum_exp.odin 41) — **proved** — if no float is NaN or infinite, trusting exp_f64
- `log_sum_exp` (test/toccata/log_sum_exp/log_sum_exp.odin 50) — **proved** — if no float is NaN or infinite, trusting exp_f64, ln_f64
- `gaussian` (test/toccata/log_sum_exp/log_sum_exp.odin 66) — **proved** — if no float is NaN or infinite, trusting exp_f64
- `density` (test/toccata/log_sum_exp/log_sum_exp.odin 73) — **proved** — if no float is NaN or infinite, trusting exp_f64
- `log_density` (test/toccata/log_sum_exp/log_sum_exp.odin 106) — **proved** — if no float is NaN or infinite, trusting exp_f64, log2_f64
- `slse` (test/toccata/log_sum_exp/log_sum_exp.odin 113) — **proved** — if no float is NaN or infinite, trusting exp_f64, log2_f64
- `div_limb` (test/toccata/multiprecision/div.odin 8) — **proved** — trusting div_u64
- `mul_limb` (test/toccata/multiprecision/mul.odin 8) — **proved** — trusting mul_u64
- `add_mul_limb` (test/toccata/multiprecision/mul.odin 21) — **proved** — trusting mul_u64
- `sub_mul_limb` (test/toccata/multiprecision/mul.odin 35) — **proved** — trusting mul_u64
- `mul` (test/toccata/multiprecision/mul.odin 49) — **proved** — trusting mul_u64
- `mul_signed` (test/toccata/multiprecision/signed.odin 22) — **proved** — trusting mul_u64
- `compile` (test/toccata/registers/registers.odin 120) — **proved** — if no ensure stops it in compile
- `needed` (test/toccata/registers/registers.odin 154) — **proved** — if no ensure stops it in needed
- `compile_best` (test/toccata/registers/registers.odin 171) — **proved** — if no ensure stops it in needed
- `run` (test/toccata/symbolic/symbolic.odin 171) — **proved** — if it terminates
- `assigned` (test/toccata/symbolic/symbolic.odin 490) — **proved** — if no ensure stops it in assigned
- `is_possible` (test/toccata/symbolic/symbolic.odin 515) — **trusted** — without a proof
- `rand_below` (test/toccata/vacid_0_build_maze/vacid_0_build_maze.odin 97) — **proved** — trusting int_range
- `build_maze` (test/toccata/vacid_0_build_maze/vacid_0_build_maze.odin 110) — **proved** — if it terminates, trusting int_range
- `even_is_right` (test/together/together.1prover 8) — **proved** — together with odd_is_right
- `odd_is_right` (test/together/together.1prover 9) — **proved** — together with even_is_right
- `not_more` (test/together/together.1prover 30) — **proved** — together with not_more_of
- `not_more_of` (test/together/together.1prover 31) — **proved** — together with not_more
- `twice` (test/together/together.1prover 42) — **proved** — together with all_twice
- `all_twice` (test/together/together.1prover 43) — **proved** — together with twice
- `here` (test/together/together.1prover 47) — **proved** — together with there
- `there` (test/together/together.1prover 48) — **proved** — together with here
- `step` (test/wrong/language/lost_lemmas/lost_lemmas.odin 12) — **trusted** — without a proof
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

- `shortest_way` (test/advent/day09.odin 20) — **not proved** — maybe the return breaks 'ensures is_way(distances, city, left, result)'
- `best_seating` (test/advent/day13.odin 24) — **not proved** — maybe the return breaks 'ensures is_seating(happiness, first, previous, left, result)'

### `test/boldo`

- `malcolm1` (test/boldo/malcolm/malcolm.odin 10) — **not proved** — maybe the return breaks 'ensures result == 2'
- `dekker` (test/boldo/dekker/dekker.odin 12) — **not proved** — maybe the return breaks 'ensures #Real(x*y == xy + result)'

### `test/language`

- `sort` (test/language/clauses/clauses.odin 45) — **not proved** — maybe the return breaks 'ensures is_sorted(a)'
- `gcd` (test/language/clauses/clauses.odin 92) — **not proved** — search budget exhausted

### `test/toccata/binary_heaps`

- `extract_min` (test/toccata/binary_heaps/heap.odin 53) — **not proved** — search budget exhausted
- `heap_sort` (test/toccata/binary_heaps/heap_sort.odin 6) — **not proved** — without extract_min
- `test_harness` (test/toccata/binary_heaps/heap_sort.odin 24) — **not proved** — without heap_sort

### `test/toccata/bitwalker`

- `poke_8bit_array` (test/toccata/bitwalker/bitwalker.odin 78) — **not proved** — maybe the return breaks 'ensures forall i in 0..<8 * len(addr) :: i != pos ==> nth8_stream(addr, i) == old(nth8_stream(addr, i))'
- `peek` (test/toccata/bitwalker/bitwalker.odin 92) — **not proved** — search budget exhausted
- `poke` (test/toccata/bitwalker/bitwalker.odin 119) — **not proved** — without poke_8bit_array
- `peekthenpoke` (test/toccata/bitwalker/bitwalker.odin 139) — **not proved** — maybe the return breaks 'ensures peek(start, width, addr) == peek(start, width, old(addr))'
- `pokethenpeek` (test/toccata/bitwalker/bitwalker.odin 150) — **not proved** — maybe the return breaks 'ensures (width == 64 || value >> uint(width) == 0) ==> result == value'

### `test/toccata/double_wp`

- `loops` (test/toccata/double_wp/double_wp.odin 188) — **not proved** — search budget exhausted
- `compile` (test/toccata/double_wp/double_wp.odin 198) — **not proved** — search budget exhausted
- `compile_program` (test/toccata/double_wp/double_wp.odin 223) — **not proved** — without compile

### `test/toccata/edit_distance`

- `distance` (test/toccata/edit_distance/edit_distance.odin 30) — **not proved** — search budget exhausted

### `test/toccata/euler_sieve`

- `cross_out` (test/toccata/euler_sieve/euler_sieve.odin 96) — **not proved** — search budget exhausted
- `euler_sieve` (test/toccata/euler_sieve/euler_sieve.odin 213) — **not proved** — without cross_out

### `test/toccata/infinity_of_primes`

- `infinity_of_primes` (test/toccata/infinity_of_primes/infinity_of_primes.odin 37) — **not proved** — maybe 'invariant x >= 1' isn't kept by an iteration

### `test/toccata/inverse_in_place`

- `inverse_in_place` (test/toccata/inverse_in_place/inverse_in_place.odin 36) — **not proved** — maybe 'invariant i <= m' doesn't hold before the loop

### `test/toccata/kleene_algebra`

- `star_unfold_left` (test/toccata/kleene_algebra/kleene_algebra.odin 505) — **not proved** — search budget exhausted
- `star_unfold_right` (test/toccata/kleene_algebra/kleene_algebra.odin 515) — **not proved** — maybe what it says isn't always true

### `test/toccata/kmp`

- `initnext` (test/toccata/kmp/kmp.odin 60) — **not proved** — search budget exhausted
- `kmp` (test/toccata/kmp/kmp.odin 96) — **not proved** — maybe 'invariant forall k in 0..<i - j :: !matches(a, k, p, 0, m)' isn't kept by an iteration

### `test/toccata/knuth_prime_numbers`

- `bertrand_postulate` (test/toccata/knuth_prime_numbers/knuth_prime_numbers.odin 33) — **not proved** — maybe what it says isn't always true
- `test` (test/toccata/knuth_prime_numbers/knuth_prime_numbers.odin 59) — **not proved** — search budget exhausted
- `prime_numbers` (test/toccata/knuth_prime_numbers/knuth_prime_numbers.odin 73) — **not proved** — search budget exhausted

### `test/toccata/largest_prime_factor`

- `smallest_divisor` (test/toccata/largest_prime_factor/largest_prime_factor.odin 38) — **not proved** — maybe the call of smallest_divisor breaks its 'requires forall i in 2..<d :: !divides(i, n)'
- `largest_prime_factor` (test/toccata/largest_prime_factor/largest_prime_factor.odin 54) — **not proved** — search budget exhausted

### `test/toccata/maximum_subarray`

- `algo3` (test/toccata/maximum_subarray/maximum_subarray.odin 196) — **not proved** — search budget exhausted
- `algo3_top` (test/toccata/maximum_subarray/maximum_subarray.odin 255) — **not proved** — without algo3

### `test/toccata/optimal_replay`

- `distance_all` (test/toccata/optimal_replay/optimal_replay.odin 33) — **not proved** — search budget exhausted
- `replay` (test/toccata/optimal_replay/optimal_replay.odin 69) — **not proved** — without distance_all

### `test/toccata/patience`

- `play_game` (test/toccata/patience/patience.odin 122) — **not proved** — maybe the return breaks 'ensures exists s: ^Cards :: increasing(s) && subsequence(s, input) && pile_length(s) == count_piles(result)'

### `test/toccata/queens_bv`

- `t` (test/toccata/queens_bv/queens_bv.odin 51) — **not proved** — maybe 'invariant f >= 0' isn't kept by an iteration
- `queens` (test/toccata/queens_bv/queens_bv.odin 76) — **not proved** — maybe the return breaks 'ensures result <= 1 << 24'

### `test/toccata/random_access_list`

- `lookup` (test/toccata/random_access_list/random_access_list.odin 201) — **not proved** — maybe the return breaks 'ensures block_length(result) == two(lev(l))'
- `value_at` (test/toccata/random_access_list/random_access_list.odin 216) — **not proved** — maybe the call of lookup breaks its 'requires i < sized(l)'
- `tail` (test/toccata/random_access_list/random_access_list.odin 226) — **not proved** — search budget exhausted
- `update` (test/toccata/random_access_list/random_access_list.odin 240) — **not proved** — search budget exhausted
- `update_value` (test/toccata/random_access_list/random_access_list.odin 258) — **not proved** — maybe the return breaks 'ensures content(result) == replaced_values(content(l), i, value)'
- `fupdate` (test/toccata/random_access_list/random_access_list.odin 312) — **not proved** — maybe the return breaks 'ensures len(content(result)) == len(content(l))'

### `test/toccata/residual`

- `accepts_epsilon` (test/toccata/residual/residual.odin 107) — **not proved** — maybe the return breaks 'ensures forall w: string, from: Zahl :: result == mem_r(w, from, from, r)'
- `residual` (test/toccata/residual/residual.odin 132) — **not proved** — maybe the return breaks 'ensures forall w: string :: mem_w(w, result) == mem_first(c, w, r)'
- `decide_mem` (test/toccata/residual/residual.odin 163) — **not proved** — maybe 'invariant forall from: Zahl :: mem_r(w, from, len(w), r2) == mem_r(w, from, len(w), r)' isn't kept by an iteration

### `test/toccata/sf`

- `sqrt` (test/toccata/sf/sf.odin 89) — **not proved** — maybe 'invariant 0 <= z2' isn't kept by an iteration

### `test/toccata/sieve`

- `sieve` (test/toccata/sieve/sieve.odin 17) — **not proved** — maybe 'invariant forall j in 2..<i :: t[j] ==> is_prime(j)' isn't kept by an iteration

### `test/toccata/space_saving`

- `space_saving` (test/toccata/space_saving/space_saving.odin 65) — **not proved** — maybe 'invariant forall i in 0..<k :: c[i] >= 0' isn't kept by an iteration

### `test/toccata/symbolic`

- `explore` (test/toccata/symbolic/symbolic.odin 551) — **not proved** — search budget exhausted
- `explore_all` (test/toccata/symbolic/symbolic.odin 591) — **not proved** — without explore
- `explore_loop` (test/toccata/symbolic/symbolic.odin 604) — **not proved** — without explore, explore_loop_all
- `explore_loop_all` (test/toccata/symbolic/symbolic.odin 629) — **not proved** — without explore_loop

### `test/toccata/tortoise_and_hare`

- `first_meeting_index` (test/toccata/tortoise_and_hare/tortoise_and_hare.odin 25) — **not proved** — maybe 'invariant n <= len(next) + 1' isn't kept by an iteration
- `tortoise_and_hare` (test/toccata/tortoise_and_hare/tortoise_and_hare.odin 49) — **not proved** — maybe 'invariant i <= len(next)' isn't kept by an iteration

### `test/toccata/verifythis_2016_tree_traversal`

- `mark_tree` (test/toccata/verifythis_2016_tree_traversal/verifythis_2016_tree_traversal.odin 149) — **not proved** — maybe the return breaks 'ensures forall i in 0..<len(left) :: old(mark)[i] ==> mark[i]'
- `in_order` (test/toccata/verifythis_2016_tree_traversal/verifythis_2016_tree_traversal.odin 169) — **not proved** — maybe 'invariant forall i in 0..<n :: out[i] == nth_in_order(value, s, i)' isn't kept by an iteration

### `test/toccata/verifythis_2017_maximum_sum_submatrix`

- `maximum_submatrix` (test/toccata/verifythis_2017_maximum_sum_submatrix/verifythis_2017_maximum_sum_submatrix.odin 70) — **not proved** — search budget exhausted

### `test/toccata/verifythis_2019_ghc_sort`

- `ghc_sort` (test/toccata/verifythis_2019_ghc_sort/verifythis_2019_ghc_sort.odin 155) — **not proved** — maybe the call of merge_pair breaks its 'requires forall k in 0..<count :: 0 <= start[k] && 0 <= length[k] && length[k] <= len(tmp) - start[k]'

### `test/toccata/verifythis_2021_shearsort`

- `sort_column` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 137) — **not proved** — search budget exhausted
- `sort_all_columns` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 202) — **not proved** — maybe 'invariant forall j in 0..<tid :: column_sorted(m, n, n, j)' isn't kept by an iteration
- `shear_sort` (test/toccata/verifythis_2021_shearsort/verifythis_2021_shearsort.odin 219) — **not proved** — maybe the return breaks 'ensures snake_order(m, n)'

### `test/toccata/verifythis_2021_shearsort_modified`

- `sort_column` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 141) — **not proved** — search budget exhausted
- `sort_all_columns` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 214) — **not proved** — search budget exhausted
- `shear_sort` (test/toccata/verifythis_2021_shearsort_modified/verifythis_2021_shearsort_modified.odin 237) — **not proved** — maybe an iteration makes nothing smaller

### `test/toccata/verifythis_fm2012_LRS`

- `sort` (test/toccata/verifythis_fm2012_LRS/verifythis_fm2012_LRS.odin 129) — **not proved** — search budget exhausted
- `create` (test/toccata/verifythis_fm2012_LRS/verifythis_fm2012_LRS.odin 170) — **not proved** — without sort

### `test/toccata/warshall_algorithm`

- `transitive_closure` (test/toccata/warshall_algorithm/warshall_algorithm.odin 43) — **not proved** — search budget exhausted

### `test/toccata/wrap_lines`

- `wrap_lines_plus` (test/toccata/wrap_lines/wrap_lines.odin 94) — **not proved** — search budget exhausted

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
- `behind_wrong` (test/wrong/language/defined/defined.odin 9) — **not proved** — 'a[len(a)]' in 'ensures a[len(a)] == a[len(a)]' is only there if 'len(a)' is in 0..<len(a)
- `first_wrong` (test/wrong/language/defined/defined.odin 12) — **not proved** — 'a[0]' in 'ensures a[0] == a[0]' is only there if '0' is in 0..<len(a)
- `in_requires_wrong` (test/wrong/language/defined/defined.odin 15) — **not proved** — 'a[0]' in 'requires a[0] == 42' is only there if '0' is in 0..<len(a)
- `divided_wrong` (test/wrong/language/defined/defined.odin 18) — **not proved** — 'x / y' in 'ensures x / y == x / y' is only there if 'y' isn't 0
- `pointer_wrong` (test/wrong/language/defined/defined.odin 21) — **not proved** — 'p.value' in 'ensures p.value == p.value' is only there if 'p' isn't nil
- `all_wrong` (test/wrong/language/defined/defined.odin 24) — **not proved** — 'a[i]' in 'ensures forall i in 0..=len(a) :: a[i] == a[i]' is only there if 'i' is in 0..<len(a)
- `part_wrong` (test/wrong/language/defined/defined.odin 27) — **not proved** — 'a[1:3]' in 'ensures a[1:3] == a[1:3]' is only there if both ends are in 0..=len(a)
- `index_wrong` (test/wrong/language/defined/defined.odin 30) — **not proved** — 'a[result]' in 'ensures a[result] == a[result]' is only there if 'result' is in 0..<len(a)
- `olds_wrong` (test/wrong/language/defined/defined.odin 33) — **not proved** — 'a[1]' in 'ensures old(a[1]) == old(a[1])' is only there if '1' is in 0..<len(a)
- `no_such_loop_wrong` (test/wrong/language/contracts/code.odin 3) — **not verified** — some of its clauses are broken
- `no_such_label_wrong` (test/wrong/language/contracts/code.odin 9) — **not verified** — some of its clauses are broken
- `two_places_wrong` (test/wrong/language/contracts/code.odin 15) — **not verified** — some of its clauses are broken
- `no_place_wrong` (test/wrong/language/contracts/code.odin 22) — **not verified** — some of its clauses are broken
- `other_code_wrong` (test/wrong/language/contracts/code.odin 25) — **not verified** — its code has changed since its clauses were written, see above
- `false_wrong` (test/wrong/language/contracts/code.odin 27) — **wrong** — the return breaks 'ensures result > x'
- `in_a_comment_wrong` (test/wrong/language/contracts/code.odin 29) — **not verified** — some of its clauses are broken
- `remove_next_wrong` (test/wrong/language/nodes/nodes.odin 18) — **not proved** — maybe it changes something that isn't in 'modifies node.next'
- `moved_wrong` (test/wrong/language/nodes/nodes.odin 26) — **not proved** — maybe it changes something that isn't in 'modifies node.next.value'
- `alias_wrong` (test/wrong/language/nodes/nodes.odin 33) — **not proved** — maybe it changes something that isn't in 'modifies a.value'
- `caller_wrong` (test/wrong/language/nodes/nodes.odin 37) — **not proved** — maybe the return breaks 'ensures b.next == old(b.next)'
- `forget_other_wrong` (test/wrong/language/nodes/nodes.odin 41) — **not proved** — maybe it changes something that isn't in 'modifies a.children[:]'
- `escape_wrong` (test/wrong/language/proofs/proofs.1prover 4) — **wrong** — what it says isn't always true
- `false_wrong` (test/wrong/language/proofs/proofs.1prover 8) — **wrong** — what it says isn't always true
- `circle_wrong` (test/wrong/language/proofs/proofs.1prover 12) — **wrong** — what it says isn't always true
- `other_case_wrong` (test/wrong/language/proofs/proofs.1prover 16) — **wrong** — what it says isn't always true
- `let_wrong` (test/wrong/language/proofs/proofs.1prover 20) — **wrong** — what it says isn't always true
- `swap_wrong` (test/wrong/language/modifies/modifies.odin 12) — **wrong** — it changes something that isn't in 'modifies a[i]'
- `for_a_moment_wrong` (test/wrong/language/modifies/modifies.odin 17) — **not proved** — maybe it changes something that isn't in 'modifies a[0]'
- `moved_wrong` (test/wrong/language/modifies/modifies.odin 27) — **wrong** — it changes something that isn't in 'modifies a[n]'
- `clear_part_wrong` (test/wrong/language/modifies/modifies.odin 42) — **wrong** — it changes something that isn't in 'modifies a[lo:hi]'
- `in_a_part_wrong` (test/wrong/language/modifies/modifies.odin 48) — **wrong** — it changes something that isn't in 'modifies a[lo:hi]'
- `caller_wrong` (test/wrong/language/modifies/modifies.odin 55) — **wrong** — the return breaks 'ensures a[3] == old(a[3])'
- `caller_of_part_wrong` (test/wrong/language/modifies/modifies.odin 59) — **not proved** — maybe it changes something that isn't in 'modifies a[2:6]'
- `gives_more_wrong` (test/wrong/language/modifies/modifies.odin 67) — **not proved** — maybe it changes something that isn't in 'modifies a[2:6]'
- `pay_wrong` (test/wrong/language/modifies/modifies.odin 74) — **wrong** — it changes something that isn't in 'modifies account.balance'
- `put_wrong` (test/wrong/language/modifies/modifies.odin 85) — **not proved** — maybe it changes something that isn't in 'modifies m[key]'
- `put_and_drop_wrong` (test/wrong/language/modifies/modifies.odin 89) — **not proved** — maybe the return breaks 'ensures 5 in m'
- `no_place_wrong` (test/wrong/language/modifies/modifies.odin 92) — **not verified** — 'n' isn't a place that a caller can see: a parameter, and maybe .field, [i] or [from:to] after it
- `no_place_2_wrong` (test/wrong/language/modifies/modifies.odin 95) — **not verified** — 'a[0] + 1' isn't a place that a caller can see: a parameter, and maybe .field, [i] or [from:to] after it
- `both_wrong` (test/wrong/language/witnesses/witnesses.odin 46) — **not verified** — 'x' could be u8 or Zahl here, so it needs its type: 'x: u8'
- `caller_wrong` (test/wrong/language/witnesses/witnesses.odin 18) — **wrong** — the return breaks 'ensures result >= 0'
- `other_wrong` (test/wrong/language/witnesses/witnesses.odin 23) — **wrong** — the return breaks 'ensures result <= n'
- `changes_it_wrong` (test/wrong/language/witnesses/witnesses.odin 26) — **not verified** — 'n' is a witness, so it stays what it is. 'ghost n: ...' is for what changes
- `labels_wrong` (test/wrong/language/witnesses/witnesses.odin 32) — **wrong** — the return breaks 'ensures a[0] == old(a[0]) + len(a) - 1'
- `falls_through_wrong` (test/wrong/overview/overview.odin 7) — **wrong** — the return breaks 'ensures result == 1'
- `order_of_defers_wrong` (test/wrong/overview/overview.odin 16) — **wrong** — the return breaks 'ensures result == 21'
- `result_that_starts_as_something_wrong` (test/wrong/overview/overview.odin 19) — **wrong** — the return breaks 'ensures n == 0'
- `reversed_wrong` (test/wrong/overview/overview.odin 22) — **wrong** — the return breaks 'ensures result == 12'
- `out_of_a_block_wrong` (test/wrong/overview/overview.odin 25) — **wrong** — the return breaks 'ensures result == 1'
- `bits_of_nan_wrong` (test/wrong/overview/overview.odin 30) — **not proved** — maybe the return breaks 'ensures result'
- `through_a_float_wrong` (test/wrong/overview/overview.odin 33) — **not proved** — maybe the return breaks 'ensures result == x'
- `order_after_remove_wrong` (test/wrong/overview/overview.odin 37) — **wrong** — the return breaks 'ensures forall k in 0..<len(a) :: a[k] == old(a)[k]'
- `longer_wrong` (test/wrong/overview/overview.odin 40) — **wrong** — the return breaks 'ensures len(a) == n'
- `capacity_wrong` (test/wrong/overview/overview.odin 43) — **wrong** — the return breaks 'ensures result == len(a)'
- `sorted_wrong` (test/wrong/overview/overview.odin 47) — **wrong** — the return breaks 'ensures a[0] == old(a)[0]'
- `variadic_wrong` (test/wrong/overview/overview.odin 50) — **wrong** — the return breaks 'ensures result == 3'
- `print_wrong` (test/wrong/overview/overview.odin 55) — **not proved** — maybe an index of 'a' is out of bounds
- `build_wrong` (test/wrong/overview/overview.odin 59) — **not proved** — maybe the return breaks 'ensures result == 2'
- `nil_procedure_wrong` (test/wrong/overview/overview.odin 62) — **not proved** — maybe 'g' is nil when it is called
- `unwritten_wrong` (test/wrong/overview/overview.odin 65) — **wrong** — the return breaks 'ensures result == 0'
- `other_branch_wrong` (test/wrong/overview/overview.odin 72) — **wrong** — the return breaks 'ensures result == 1'
- `smaller_wrong` (test/wrong/own_names/own_names.odin 18) — **wrong** — the return breaks 'ensures result <= b'
- `first_wrong` (test/wrong/own_names/own_names.odin 21) — **wrong** — the return breaks 'ensures result == a[0]'
- `length_wrong` (test/wrong/own_names/own_names.odin 24) — **wrong** — the return breaks 'ensures result > 0'
- `own_delete_wrong` (test/wrong/own_names/own_names.odin 32) — **not verified** — in delete — a loop in a procedure without clauses isn't supported
- `own_assert_wrong` (test/wrong/own_names/own_names.odin 38) — **wrong** — the return breaks 'ensures a[0] == 5'
- `pointer_wrong` (test/wrong/places/places.odin 10) — **wrong** — the return breaks 'ensures result == 1'
- `second_pointer_wrong` (test/wrong/places/places.odin 13) — **wrong** — the return breaks 'ensures result == 1'
- `pointer_to_a_field_wrong` (test/wrong/places/places.odin 16) — **wrong** — the return breaks 'ensures result == 1'
- `pointer_to_an_element_wrong` (test/wrong/places/places.odin 20) — **wrong** — the return breaks 'ensures result == 0'
- `one_of_two_wrong` (test/wrong/places/places.odin 23) — **wrong** — the return breaks 'ensures result == 1'
- `new_in_a_loop_wrong` (test/wrong/places/places.odin 28) — **wrong** — the return breaks 'ensures result == 0'
- `shadow_in_a_loop_wrong` (test/wrong/places/places.odin 32) — **wrong** — the return breaks 'ensures result == 3'
- `part_in_a_loop_wrong` (test/wrong/places/places.odin 45) — **wrong** — the return breaks 'ensures result == 0'
- `part_wrong` (test/wrong/places/places.odin 48) — **wrong** — the return breaks 'ensures result == 2'
- `reference_wrong` (test/wrong/places/places.odin 51) — **wrong** — the return breaks 'ensures result == 1'
- `call_wrong` (test/wrong/places/places.odin 57) — **wrong** — the return breaks 'ensures result == 1'
- `far_away_wrong` (test/wrong/places/places.odin 69) — **wrong** — the return breaks 'ensures result == 1'
- `using_wrong` (test/wrong/places/places.odin 74) — **wrong** — the return breaks 'ensures result == 1'
- `using_in_a_loop_wrong` (test/wrong/places/places.odin 78) — **wrong** — the return breaks 'ensures result == 0'
- `longer_in_a_loop_wrong` (test/wrong/places/places.odin 82) — **not verified** — a loop over 'a' that changes how long it is, isn't supported
- `defer_wrong` (test/wrong/places/places.odin 94) — **wrong** — the return breaks 'ensures result == 5'
- `defer_in_a_block_wrong` (test/wrong/places/places.odin 97) — **wrong** — the return breaks 'ensures result == 1'
- `same_key_wrong` (test/wrong/places/places.odin 100) — **wrong** — the return breaks 'ensures result == 2'
- `keys_of_a_loop_wrong` (test/wrong/places/places.odin 103) — **wrong** — the return breaks 'ensures result == 1'
- `cleared_wrong` (test/wrong/places/places.odin 107) — **not proved** — maybe the return breaks 'ensures result'
- `empty_is_nil_wrong` (test/wrong/places/places.odin 111) — **wrong** — the return breaks 'ensures result'
- `one_wrong` (test/wrong/when/one.odin 8) — **not proved** — maybe the return breaks 'ensures result == 20 + SHARED'
- `two_wrong` (test/wrong/when/two.odin 12) — **not proved** — maybe the return breaks 'ensures result == 10 + LAST'
- `shadow_wrong` (test/wrong/language/names/names.1prover 5) — **wrong** — what it says isn't always true
- `capture_wrong` (test/wrong/language/names/names.1prover 7) — **wrong** — what it says isn't always true
- `exists_wrong` (test/wrong/language/names/names.1prover 9) — **wrong** — what it says isn't always true
- `element_wrong` (test/wrong/language/names/names.1prover 11) — **wrong** — what it says isn't always true
- `element_capture_wrong` (test/wrong/language/names/names.1prover 13) — **wrong** — what it says isn't always true
- `range_wrong` (test/wrong/language/names/names.1prover 16) — **wrong** — what it says isn't always true
- `earlier_range_wrong` (test/wrong/language/names/names.1prover 18) — **wrong** — what it says isn't always true
- `hint_wrong` (test/wrong/language/names/names.1prover 20) — **wrong** — what it says isn't always true
- `less_wrong` (test/wrong/language/names/names.1prover 23) — **wrong** — what it says isn't always true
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
- `steps_wrong` (test/wrong/language/lost_lemmas/lost_lemmas.odin 8) — **wrong** — what it says isn't always true
- `written_wrong` (test/wrong/language/lost_lemmas/lost_lemmas.odin 16) — **not proved** — 'invariant total >= 0' isn't kept by an iteration
- `last_wrong` (test/wrong/language/lost_lemmas/lost_lemmas.odin 24) — **not proved** — maybe the return breaks 'ensures result >= 0'
- `first_wrong` (test/wrong/language/lost_lemmas/lost_lemmas.odin 31) — **wrong** — the return breaks 'ensures len(a) == 0 || result >= 0'
- `sum_wrong` (test/wrong/language/lost_lemmas/lost_lemmas.odin 40) — **not proved** — maybe the return breaks 'ensures result >= 0'
- `prefix_wrong` (test/wrong/language/library/library.odin 24) — **wrong** — what it says isn't always true
- `sum_wrong` (test/wrong/language/library/library.odin 25) — **wrong** — what it says isn't always true
- `is_inside_wrong` (test/wrong/language/library/library.odin 26) — **wrong** — what it says isn't always true
- `largest_wrong` (test/wrong/language/library/library.odin 6) — **wrong** — the return breaks 'ensures result == max_value(a)'
- `changed_wrong` (test/wrong/language/library/library.odin 14) — **wrong** — the return breaks 'ensures unchanged(a)'
- `same_wrong` (test/wrong/language/library/library.odin 18) — **wrong** — the return breaks 'ensures i == j'
- `add_wrong` (test/wrong/language/library/library.odin 21) — **wrong** — the return breaks 'ensures Zahl(result) == Zahl(a) + b'
- `one_more_is_a_float_wrong` (test/wrong/reals/reals.odin 18) — **wrong** — what it says isn't always true
- `rounded_twice_wrong` (test/wrong/reals/reals.odin 19) — **not proved** — maybe what it says isn't always true
- `less_than_a_million_wrong` (test/wrong/reals/reals.odin 85) — **wrong** — what it says isn't always true
- `square_grows_wrong` (test/wrong/reals/reals.odin 86) — **wrong** — what it says isn't always true
- `nothing_between_wrong` (test/wrong/reals/reals.odin 87) — **wrong** — what it says isn't always true
- `no_root_at_all_wrong` (test/wrong/reals/reals.odin 94) — **not proved** — maybe what it says isn't always true
- `exact_sum_wrong` (test/wrong/reals/reals.odin 9) — **wrong** — the return breaks 'ensures #Real result == x + y'
- `half_of_the_error_wrong` (test/wrong/reals/reals.odin 15) — **wrong** — the return breaks 'ensures #Real abs(result - (x + y)) <= abs(x + y) / (1 << 54)'
- `written_tenth_wrong` (test/wrong/reals/reals.odin 23) — **wrong** — the return breaks 'ensures #Real result == 0.1'
- `below_a_tenth_wrong` (test/wrong/reals/reals.odin 30) — **wrong** — the return breaks 'ensures x == 0.1'
- `zero_by_zero_wrong` (test/wrong/reals/reals.odin 34) — **wrong** — the return breaks 'ensures !fp_is_nan(result)'
- `middle_wrong` (test/wrong/reals/reals.odin 40) — **wrong** — the return breaks 'ensures fp_is_finite(result)'
- `infinite_sum_wrong` (test/wrong/reals/reals.odin 46) — **wrong** — the return breaks 'ensures #Real result >= x || result >= y'
- `not_a_number_less_wrong` (test/wrong/reals/reals.odin 53) — **not proved** — it asks about NaN or infinity. With numbers that isn't known, and with the bits it isn't proved
- `in_brackets_wrong` (test/wrong/reals/reals.odin 60) — **wrong** — the return breaks 'ensures #Real x + 1 == x'
- `all_the_same_wrong` (test/wrong/reals/reals.odin 63) — **wrong** — the return breaks 'ensures forall x: f64 :: x == x'
- `which_zero_wrong` (test/wrong/reals/reals.odin 66) — **wrong** — the return breaks 'ensures !fp_is_negative_zero(x)'
- `half_is_above_zero_wrong` (test/wrong/reals/reals.odin 72) — **wrong** — the return breaks 'ensures #Real(result > 0)'
- `exact_total_wrong` (test/wrong/reals/reals.odin 79) — **wrong** — the return breaks 'ensures #Real(result == sum_of(a, len(a)))'
- `large_wrong` (test/wrong/reals/reals.odin 103) — **wrong** — the return breaks 'ensures result == 0'
- `one_is_lost_wrong` (test/wrong/reals/reals.odin 107) — **wrong** — the return breaks 'ensures #Real result == x + 1'
- `beside_an_int_wrong` (test/wrong/reals/reals.odin 111) — **wrong** — the return breaks 'ensures result == 0'
- `largest_wrong` (test/wrong/reals/reals.odin 118) — **wrong** — the return breaks 'ensures #Real result == a'
- `one_more_wrong` (test/wrong/language/sums/sums.odin 7) — **not proved** — 'k + 1', calculated as int in 'twice(k + 1) == twice(k) + 2', can overflow
- `both_wrong` (test/wrong/language/sums/sums.odin 11) — **not proved** — 'a + 1', calculated as u8 in 'ensures a + 1 == Zahl(256)', can overflow
- `after_wrong` (test/wrong/language/sums/sums.odin 14) — **wrong** — the return breaks 'ensures Zahl(a + 1) == 256'
- `sum_wrong` (test/wrong/language/sums/sums.odin 17) — **not proved** — 'a + b', calculated as int in 'requires a + b <= Zahl(max(int))', can overflow
- `unguarded_wrong` (test/wrong/language/sums/sums.odin 20) — **not proved** — 'n + 1', calculated as int in 'ensures n + 1 > Zahl(n)', can overflow
- `again_wrong` (test/wrong/together/together.1prover 6) — **wrong** — what it says isn't always true
- `again2_wrong` (test/wrong/together/together.1prover 7) — **wrong** — what it says isn't always true
- `down_wrong` (test/wrong/together/together.1prover 10) — **not proved** — without up_wrong
- `up_wrong` (test/wrong/together/together.1prover 11) — **wrong** — what it says isn't always true
- `short_wrong` (test/wrong/together/together.1prover 14) — **wrong** — what it says isn't always true
- `long_wrong` (test/wrong/together/together.1prover 15) — **wrong** — what it says isn't always true
- `below_wrong` (test/wrong/together/together.1prover 18) — **wrong** — what it says isn't always true
- `below2_wrong` (test/wrong/together/together.1prover 19) — **wrong** — what it says isn't always true
- `first_wrong` (test/wrong/together/together.1prover 22) — **wrong** — what it says isn't always true
- `second_wrong` (test/wrong/together/together.1prover 23) — **wrong** — what it says isn't always true
- `third_wrong` (test/wrong/together/together.1prover 24) — **wrong** — what it says isn't always true
- `even_wrong` (test/wrong/together/together.1prover 28) — **not proved** — without first_wrong, never_even_wrong, never_odd_wrong, odd_wrong
- `odd_wrong` (test/wrong/together/together.1prover 29) — **not proved** — without even_wrong, first_wrong, never_even_wrong, never_odd_wrong
- `never_even_wrong` (test/wrong/together/together.1prover 30) — **not proved** — without even_wrong, never_odd_wrong, odd_wrong
- `never_odd_wrong` (test/wrong/together/together.1prover 31) — **not proved** — without even_wrong, never_even_wrong, odd_wrong
- `same_wrong` (test/wrong/together/together.1prover 50) — **wrong** — what it says isn't always true
- `all_same_wrong` (test/wrong/together/together.1prover 51) — **wrong** — what it says isn't always true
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
- `twice_wrong` (test/wrong/foralls.odin 14) — **wrong** — the return breaks 'ensures forall v: int :: (exists i in 0..<len(a), j in 0..<len(a) :: i != j && a[i] == v && a[j] == v) ==> v == 0'
- `neighbours_wrong` (test/wrong/foralls.odin 23) — **wrong** — the return breaks 'ensures forall v: int :: (exists i in 0..<len(a), j in 0..<len(b) :: a[i] == v && b[j] == v + 1) ==> v < 0'
- `all_values_wrong` (test/wrong/foralls.odin 26) — **wrong** — the return breaks 'ensures forall v: int :: (exists i in 0..<len(a) :: a[i] == v) || v < 0'
- `large_value_wrong` (test/wrong/foralls.odin 29) — **wrong** — the return breaks 'ensures forall v: int :: !(exists i in 0..<len(a) :: a[i] == v && v > 5)'
- `last_place_wrong` (test/wrong/foralls.odin 32) — **wrong** — the return breaks 'ensures forall i in 0..=len(a) :: (0 if i < len(a) else 1) == 0'
- `before_last_wrong` (test/wrong/foralls.odin 38) — **wrong** — the return breaks 'ensures forall i in 0..<len(a) :: (1 if i < len(a) - 1 else 0) == 1'
- `from_below_wrong` (test/wrong/foralls.odin 41) — **wrong** — the return breaks 'ensures forall i in -1..<len(a) :: (0 if i >= 0 else 1) == 0'
- `inside_wrong` (test/wrong/foralls.odin 44) — **wrong** — the return breaks 'ensures forall i in 0..<len(a) :: forall j in i..<len(a) :: (0 if j > i else 1) == 0'
- `in_same_place_wrong` (test/wrong/foralls.odin 50) — **wrong** — the return breaks 'ensures forall i in 0..<len(a), j in 0..<len(a) :: i <= j ==> (0 if i < j else 1) == 0'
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
- `the_same_sum_wrong` (test/wrong/int_results.odin 11) — **not proved** — without same_wrong
- `exact_sum_fits_wrong` (test/wrong/int_results.odin 12) — **not proved** — without same_wrong
- `next_is_larger_wrong` (test/wrong/int_results.odin 15) — **not proved** — maybe what it says isn't always true
- `fits_again_wrong` (test/wrong/int_results.odin 17) — **not proved** — maybe what it says isn't always true
- `fits_in_byte_wrong` (test/wrong/int_results.odin 19) — **not proved** — maybe what it says isn't always true
- `byte_grows_wrong` (test/wrong/int_results.odin 21) — **not proved** — maybe what it says isn't always true
- `twice_half_wrong` (test/wrong/int_results.odin 23) — **not proved** — maybe what it says isn't always true
- `overflowing_sum_wrong` (test/wrong/int_results.odin 27) — **not proved** — without same_wrong
- `positive_sum_wrong` (test/wrong/int_results.odin 34) — **not proved** — without same_wrong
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
- `swap_wrong` (test/wrong/loops.odin 96) — **not proved** — without same_wrong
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
- `absurd_wrong` (test/wrong/wrong.odin 15) — **not proved** — without down_wrong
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
- `by_size_wrong` (test/wrong/wrong.odin 40) — **wrong** — what it says isn't always true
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
- `ones_wrong` (test/wrong/wrong.odin 73) — **wrong** — what it says isn't always true
- `ones2_wrong` (test/wrong/wrong.odin 74) — **not proved** — maybe what it says isn't always true
- `exists_wrong` (test/wrong/wrong.odin 75) — **not proved** — maybe what it says isn't always true
- `forall_wrong` (test/wrong/wrong.odin 76) — **wrong** — what it says isn't always true
- `elements_wrong` (test/wrong/wrong.odin 77) — **wrong** — what it says isn't always true
- `proc_wrong` (test/wrong/wrong.odin 81) — **not proved** — without same_wrong
- `by_requires_wrong` (test/wrong/wrong.odin 87) — **not proved** — without down_wrong
- `branch_wrong` (test/wrong/wrong.odin 91) — **not proved** — without same_wrong
- `exact_wrong` (test/wrong/wrong.odin 99) — **not proved** — without down_wrong
- `in_branch_wrong` (test/wrong/wrong.odin 107) — **not proved** — without down_wrong
- `loop_wrong` (test/wrong/wrong.odin 117) — **not proved** — without same_wrong
- `string_branch_wrong` (test/wrong/wrong.odin 127) — **not proved** — without same_wrong
- `pop_wrong` (test/wrong/wrong.odin 136) — **wrong** — the return breaks 'ensures result >= 0'
- `append_wrong` (test/wrong/wrong.odin 147) — **not proved** — maybe the return breaks 'ensures result <= 100'
- `down_wrong` (test/wrong/wrong.odin 155) — **wrong** — the return breaks 'ensures result >= 0'
- `range_wrong` (test/wrong/wrong.odin 162) — **wrong** — the return breaks 'ensures result'
- `make_wrong` (test/wrong/wrong.odin 169) — **wrong** — the return breaks 'ensures result >= 0'
- `after_part_wrong` (test/wrong/wrong.odin 178) — **not proved** — without down_wrong
- `both_wrong` (test/wrong/wrong.odin 184) — **not proved** — without down_wrong
- `smallest_wrong` (test/wrong/wrong.odin 198) — **not proved** — without down_wrong
- `smallest2_wrong` (test/wrong/wrong.odin 202) — **not proved** — without same_wrong
- `smallest_text_wrong` (test/wrong/wrong.odin 206) — **not proved** — without down_wrong

</details>

Regenerate with `make verdicts`. For one folder use `python3 test/verdicts.py --only test/toccata/ropes`.
