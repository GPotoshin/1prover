# odin-prover: report and overview

25 December 2026. The times are from this Mac (4 fast and 4 slow cores, 4 proofs at once) unless it says otherwise. "Work" is what all processes
needed together. The same proof can take up to 40 % longer when the Mac is busy or warm, so small differences mean nothing.

## In short

- odin-prover reads Odin code with clauses in `// @Verif` comments, or in `.odin-prover` files next to it, and proves with Z3 that they hold for **all**
  inputs. If they don't, it shows an example.
- The first commit had one file that parsed clauses. Now there are 51 files with 19,500 lines, and 486 procedures and lemmas in `test/` are proved.
- 50 ports of Why3 programs are in `test/toccata`, 15 sorts in `test/why3`, and the first 25 days of Advent of Code 2015. Of the largest one, multiprecision, only a part.
- New on 25 December: 30 more ports, one general induction, recursive sets, structs that change through a pointer, and less code. See [The last round](#the-last-round).
- For the 21 Why3 programs that I counted first it needs about 40 % fewer helper clauses than Why3 (115 instead of 196), and for the five newest
  ones 8 instead of 77.
- New: it remembers **how** something was proved, so proving it again takes a quarter of the time. See [The budget](#the-budget).
- New: tools for writing clauses. It answers questions about a line, makes small mistakes to see if the clauses notice them, and writes JSON for other programs. See [Tools](#tools).
- The aim of 1 s for 1000 lines is reached if nothing has changed (0.03 s), not quite if all is proved again (3.1 s), and by far not the first time (12 to 13 s). The new ports are harder for each line than the old ones.
- What was impossible before is proved in seconds now. The older proofs together take as long as before, some are faster and the sorts are slower. See
  [Performance](#performance).

## What it can do

**What it checks without being asked**
- every index is inside of its slice or array
- nothing is divided by zero, and `int` overflows exactly as in Odin
- the `requires` of every called procedure
- loops and recursion come to an end. If it can't show that, the result says "if it terminates"
- `unreachable()` and `panic()` are never reached

**What can be in a clause**

| | |
|---|---|
| about procedures | `requires`, `ensures`, `decreases`, `trusted` |
| about loops | `invariant`, `label` |
| help for a proof | `assert`, `use`, `ghost` |
| definitions | `name :: pred(...) -> type { ... }`, `lemma`, `axiom`, types |
| expressions | those of Odin, and `==>`, `forall`, `exists`, `old(x)`, `at(x, label)`, `Nat` and `Zahl` (numbers without a limit) |
| built in | `is_sorted`, `is_sorted_down`, `is_permutation`, `is_swapped`, `is_disjoint`, `is_strict_weak_order`, `clamp` |
| exact numbers | `Real`, with `exp`, `ln`, `log2`, `sqrt`, `cos` and `abs`. If one number in a calculation is exact then all of it is |

**What Odin code it understands**
- `int`, `bool`, `string`, `rune`, `u8` to `u64`, `i8` to `i64`, enums, bit sets and all operators on bits
- structs, unions, pointers, also a `^Struct` that is changed (`p.count += 1`, `p^ = {}`), fixed arrays, slices, local dynamic arrays and `^[dynamic]T` as a parameter, `make`, `new_clone`, `append`
- `f32` and `f64`, where every operation is rounded, and `exp`, `ln`, `log2`, `sqrt` of `core:math`
- generics (`$T`, `Node(T)`), procedures as parameters, overloaded preds, default and named parameters
- `for` in all its forms except for the ones in [What is missing](#what-is-missing), `switch`, type switches, `break`, `continue`
- packages as in Odin, and `core:` packages through [collections/](collections)

**When a proof fails**, it says more than "unknown":

```
WRONG in absolute: the return breaks 'ensures result >= 0'
     17 | absolute :: proc(x: int) -> int { return -x if x < 0 else x }
  for example x = -9223372036854775808, returns -9223372036854775808
  there it overflows: '-x' on line 17
  it would be right if nothing overflowed
  for that it is enough to have x between -1000000000 and 1000000000
```

### Tools

| | |
|---|---|
| `-ask:"51: carry <= 1"` | Is that always true at the start of line 51? The file stays as it is. If not, it shows an example. |
| `-mutate` | Makes small mistakes in the code, one at a time, and says which ones **nobody would notice** because everything is still proved. Then a clause is missing. |
| `-assumptions` | Leaves out one part of the `requires` after the other, and says which ones nobody needs. |
| `-run` | Tries the counterexamples in real Odin: a small program calls the procedure and has to do what the example says. Only on request, because it runs your code. |
| `-stable:5` | Proves everything 5 times with other random numbers, and says which proofs only work sometimes or take a lot longer. |
| `-again` | Proves everything again, but begins with what has worked the last time. |
| `-json` | The results, messages and examples for an editor or a language model. |
| `-only:a,b` | Now also proves what these need. |

Some of that is taken from other tools: `-stable` from [Dafny](https://dafny.org/blog/2023/12/01/avoiding-verification-brittleness/) and Verus, where proofs also break by chance,
JSON and remembering the proofs from [GNATprove](https://docs.adacore.com/spark2014-docs/html/ug/en/source/how_to_view_gnatprove_output.html) and Why3, and `-mutate` from
[a study](https://arxiv.org/pdf/2507.16331) of language models that write clauses, where about half of the failures were clauses that say too little.

It tells apart *the code or the clause is wrong* (`WRONG`, with a run that shows it) from *an invariant says too little* (`NOT PROVED`, with the
state in which the round of the loop begins) and *nothing was found* (`UNKNOWN`).

## How it proves something

1. The procedure is executed once with unknown values. Whatever has to be true on the way becomes a **check**: *this path implies that condition*.
2. Every check goes to Z3 as "find a case where it's wrong". If there is none then it's proved.
3. Theorems, and difficult checks, are proved at the same time in processes of their own. If Z3 hangs or crashes, only that attempt is lost.

### Strategies that save typing

| Strategy | What it does | Where |
|---|---|---|
| Guessed invariants | Tries the `ensures` "up to i", what the loop header says, "it only grows", "the answer stays the same", what a scan has passed, "what is calculated so far and the rest of the list make the result". The ones that don't hold are thrown out until the rest proves itself. | [loops.odin](loops.odin) |
| Unrolling | A loop with a small, known number of rounds needs no invariant. | [loops.odin](loops.odin) |
| Induction | One general induction: over what gets smaller in the pred, whatever that is and however it calls itself. A number, a pointer, a length, or several in lexicographic order. | [induction.odin](induction.odin) |
| Recursive sets | A pred where nothing gets smaller, like "there is a path", is the least set with these rules. The induction is over the number of steps. | [definitions.odin](definitions.odin) |
| Witnesses | For `exists j :: ...` the numbers of the program are tried for j. | [quantifiers.odin](quantifiers.odin) |
| Automatic lemmas | One attempt knows all lemmas from above. Z3 says which ones it used. | [automatic_lemmas.odin](automatic_lemmas.odin) |
| Invented lemmas | Calculates small terms, guesses which are always equal, proves the guesses and tries again. | [discovery.odin](discovery.odin) |
| Order of procedures | For procedures that call each other or themselves it looks for the `decreases`. | [procedures_in_clauses.odin](procedures_in_clauses.odin) |
| Sums | A recursive sum of what isn't negative isn't negative, and one sum is at most another one if its parts are. | [definitions.odin](definitions.odin) |
| What a change does to a sum | After `a[i] = x` the sum over `a` is larger by x and smaller by what was there, for every pred that is like a sum. | [frames.odin](frames.odin) |
| Rewriting | Lemmas that are equations are proved by calculating both sides, in some milliseconds. | [rewriting.odin](rewriting.odin) |
| Parts of slices | What `value(a[m:], n)` has to do with `value(a, m + n)`, and which part a procedure changes. | [subslices.odin](subslices.odin) |
| Rounding errors | Adds up the errors of a nested expression with floats. | [reals.odin](reals.odin) |
| Frame facts | `sum(a, n)` stays the same if something after `n` changes. | [frames.odin](frames.odin) |

For example, this needs no invariant at all:

```odin
// @Verif requires len(a) > 0
// @Verif ensures forall k in 0..<len(a) :: a[k] <= result
// @Verif ensures exists k in 0..<len(a) :: a[k] == result
largest :: proc(a: []int) -> int {
	best := a[0]
	for x in a do if x > best do best = x
	return best
}
```

### Strategies that make Z3's search smaller

Z3 is a general solver. These use what odin-prover knows about the program:

| Strategy | What it does |
|---|---|
| Bounds first | If the clauses say that numbers are small, the overflow cases are taken out before Z3 starts. |
| Hidden definitions | `x * y`, `/`, `%`, shifts and big preds are unknown functions at first. They are only opened if the proof fails without them. |
| Strict patterns | A `forall` is used for fewer terms, so that using it doesn't create the reason to use it again. |
| Opened where the code looks | A recursive pred is opened for the nodes that the code visits, and no further. |
| Known variants | Inside of `case ^Sum`, the union is written as a `Sum` everywhere. |
| Products | With `x * y` it multiplies the inequalities that fit together, and what is left for Z3 is linear. For whole numbers it also splits into cases and solves the equations first. |
| Joined paths | Where two ways through the code meet, what both know stays known without a decision. |

### Reals and floats

`Real` is an exact number, and in the code every operation is the exact one with an error of at most 1/2^53 of the result (and 1/2^1075 for tiny ones).
So a clause can say how far a calculation is from the formula:

```odin
// @Verif ensures abs(result - sum(a, len(a))) <= (len(a) - 1) * EPS * size(a, len(a))
sum_of :: proc(a: []f64) -> f64 {
	total: f64
	for x in a do total += x
	return total
}
```

This is proved without a hint in 0.2 s. What it doesn't look at: numbers that get too big for a float ("proved if no float gets too big"), NaN, and other
ways to round. It can't show examples for floats either, so a wrong clause is only `UNKNOWN`.

### Strategies against bad luck

- **Short first, long later.** Every check gets 60 ms, then the difficult ones get several strategies at once, first with 0.7 s and then with 5 s. For the AVL
  trees at most 150 of the 721 checks needed more than the first 60 ms.
- **Restarts.** The same question with other random numbers can be 20 times faster or slower, so stuck attempts start again.
- **A small world.** Next to the long attempts another process looks for an example with short slices and small numbers. It can only show
  that something is wrong, never that it's right.

In five of the ports, the attempts after the first one that found a proof were: with all lemmas 58, Z3 by itself 27, opening preds once 23
(13 of them needed other random numbers or strict patterns), recursive functions 3. So no single strategy would be enough.

### Cache and memory

What is proved is kept in `~/.cache/odin-prover`, together with a hash of everything that the proof depends on. If nothing has changed then nothing is proved again.

If something has changed, the cache still knows **how** it was proved: which invariants were needed, and for each check which strategy, which random numbers and which lemmas. The next
proof begins with exactly these. Only what fails is searched for, see [memory.odin](memory.odin). This is never a reason to believe something: Z3 proves every check again.
If a remembered proof is slow, a second attempt with other random numbers starts next to it, and the faster one is remembered.

## Performance

### What became possible

These numbers were noted when each change was made:

| Problem | Before | After | Because of |
|---|---|---|---|
| `compile` (register allocation) | 22 s, no proof | 60 to 490 ms | strict patterns |
| `balance` (AVL) | 57 s, no proof | 0.9 s | opened where the code looks |
| puzzle with a balance | 350 s, no proof | about 1 s, 3 s of work | not noted |
| Advent day 7 | 17 s, no proof | 0.5 s | hidden shifts |
| Advent day 22 | 32 s of work | 1 s | hidden preds |

### The same files, old and new

"Old" is the version from before balance, registers, Advent and AVL. Seconds of processor time, the mean of three runs with different random
numbers, and in brackets the fastest and the slowest one:

| Files | Old | Now | |
|---|---|---|---|
| esterel | 10.1 (8.2 to 11.3) | 4.9 (4.9 to 5.0) | **2 times faster** |
| sudoku2 | 0.62 (0.5 to 0.7) | 0.40 (0.4 to 0.5) | **1.5 times faster** |
| sudoku | 6.9 (5.5 to 9.2) | 5.7 (4.9 to 6.8) | about the same |
| path_resolution | 5.4 (5.0 to 5.7) | 5.7 (4.4 to 6.6) | about the same |
| amortization, prover | 0.91, 5.7 | 1.04, 5.8 | about the same |
| symbolic | 5.4 (3.8 to 8.5) | 7.6 (7.3 to 7.9) | slower on average, but within the range of luck |
| colis | 15.4 (11.2 to 17.6) | 18.8 (15.3 to 24.4) | **a bit slower** |
| why3 (sorts) | 5.9 (5.4 to 6.4) | 8.2 (7.8 to 8.4) | **1.4 times slower** |
| all of them | 56.2 | 58.1 | the same |

So for the old files nothing was gained as a whole. What was gained is that much more can be proved, and that the sorts and others need fewer invariants.

**How this was measured matters.** The first version of this report said that symbolic was 2 times slower. That was one lucky run of the old version: with other
random numbers it needs up to twice as long as well. And "work" also counts the time in which a process only waits.

The ports of Hoare's algorithms, alpha-beta and log-sum-exp changed much in the code, but not the time of the others. Medians of 3 runs, taking turns with the
version from before: the 12 directories of Why3 programs 72 s instead of 75 s, Advent 53 s instead of 57 s. The same is proved.

### The budget

The aim is 1 s for 1000 lines, with comments and clauses. Only files with clauses are counted. "First time" is without the cache, "again" proves everything once more with the memory of how:

| | Lines | First time | Again | Again, for 1000 lines |
|---|---|---|---|---|
| all of toccata | 5,469 | 66.5 s | 12.6 s | 2.3 s |
| Advent | 912 | 18.0 s | 3.2 s | 3.5 s |
| why3 (sorts) | 621 | 3.2 s | 2.0 s | 3.1 s |
| **all of `test/`** | 8,024 | 103 s | 25 s | **3.1 s** |

These are from 25 December. On 24 December it was 49 s and 12 s for 6,284 lines: the first time became slower for each line, also for Advent (14.8 s then), and I haven't looked for the reason. If nothing has changed, all of toccata takes 0.14 s. All of `test/` takes 9 s, because the three that aren't proved are tried again. After a change only the procedures that it matters for are proved: with
another loop variable in `add` of multiprecision all of it takes 0.7 s.

What is in the way:

- The first time most attempts fail: wrong strategies, guesses that aren't invariants. That is the price for not writing them down.
- Again, more than 9 of 10 attempts prove something, and three quarters of the time is Z3 itself. To be twice as fast the questions have to become smaller.
- More processes don't help. With 8 instead of 4 it isn't faster, because the other four cores are slow ones.

### Three wrong proofs, found on 24 December

A check of all clauses against their code showed three ways in which something false was proved. All of them are closed, and everything was proved again:

- **A mistake in Z3 5.1.** With a `forall` or an `exists` in the body of a recursive function it proves that `different({1, 2}, 2)` is 1, and also that it is 2. Such a part is a function of
  its own now. 7 preds in `test/` were of that kind, and all of their theorems are still proved.
- **A lemma about `Zahl`, used with an `int`.** `x + x > x` is right for a `Zahl` and wrong for an `int`, but `use` gave it for the `int` too. Nothing in `test/` relied on that.
- **A pred with a `Zahl` parameter calculated like an `int`** if it got one. So the clause said less than what was written. Advent day 15 was only proved because of that, and needed a lemma.

And one in the counterexamples: after an index out of bounds or an access through nil odin-prover calculated on, so some examples were about runs that had stopped long before.

The clauses that said too little or assumed too much are corrected too. The worst ones: `worth` in alpha_beta was trusted with a false promise, the binary search could return 77 for "not there",
and nobody promised that the register allocation only uses the registers it has.

### Three more, found on 25 December

- **Parts of a slice:** a fact about `a[m:n]` after a change had lost its condition that the change was somewhere else.
- **`not (a == b)` for whole numbers** was read as "at least 2 apart" in the proofs with products.
- **`x << n` of an `int` in a clause** didn't overflow as in Odin.

Since then there is a test for it: `ensures 1 == 2` is added to each of 465 theorems, one at a time. None is proved. 208 are refused, for 252 there was no answer in 12 s, and 5 can't be tried that way.

### What was corrected on 24 December

- **Counterexamples that can't happen.** In the search for examples `is_permutation`, `is_swapped` and `count_equal` had no meaning, so after a sort the slice could contain anything. Now they
  are written out exactly there, numbers near the limits of `int` are tried too, and an example is a run from the start if there is one with up to 3 rounds of every loop. The hint about a bound
  that is enough also covers the numbers in a slice. For `twoSum` without its bound this takes 5 s instead of 15 s.
- **odin-prover could wait forever.** If the process that looks for small examples answered after exactly the time that it was given, odin-prover read the answer from its own standard input. It's an old
  mistake, and a test that didn't end in 14 minutes showed it.
- **A clause that breaks off**, like `ensures x ==` or `ensures -`, crashed the parser. That happens all the time with `-watch`. 200 clauses that were cut off at random places work now.
- **An invariant could be lost by a millisecond.** It took 59 ms and had 60. If it was proved before then it gets more time now, and Advent day 15 is
  proved with all seeds that I tried, also when the Mac is busy.
- **`Error: invalid pattern`.** When one branch of an `if` in a lemma is only a variable, that variable alone became a pattern. Z3 can't search for it and
  ended the attempt.
- **Without that error colis needed 43 s.** The error had ended attempts early that took far too long. The causes:
  - Every pred that makes a struct was hidden at first, also the ones with 5 terms. Every check then needed a second attempt. Now only big ones are.
  - An attempt could take 10 times as long as it should, because Z3 doesn't always notice that its time is over. Now it's at most 3 times.
  - With 55 lemmas, 6,000 instances of them were written down before Z3 even began. Now it stops at 2,000.
- **Wrong guesses of invariants** get 50 ms instead of 150 ms at first. The right ones take 5 to 40 ms, and what was only too slow gets another chance.
- **A crash and a mistake that came up on the way:** an import of a package that can't be read, and starting odin-prover in the directory of the files, where
  nothing could be proved because the built-in definitions were there twice.

Tried and thrown away: a new context of Z3 for each attempt (three proofs of registers were lost), and proofs without Z3's theory of strings (12 proofs of colis were lost).

### Loading

Reading all of `test/` takes 105 ms instead of 260 ms, because the absolute path of a file is only looked up once. With `make release` it's 35 ms. So when everything
is in the cache, `./odin-prover test/toccata` takes 45 ms instead of 246 ms. The proofs take as long as before. More about that is in `DATA_ORIENTED_PLAN.md`.

### More processes

AVL trees: 7.8 s with one, 3.5 s with two, 1.7 s with four, 1.2 s with eight.

### Compared with Why3

Its times are from its web pages: on another computer, replaying proofs that were already found. odin-prover's include the search.

| Port | Why3 | odin-prover | Work |
|---|---|---|---|
| amortization | 0.39 s | 0.40 s | 1.1 s |
| esterel | 2.1 to 2.4 s | 1.5 s | 4.5 s |
| sudoku2 | 1.68 s | 0.15 s | 0.35 s |
| register_allocation | 4.04 s | 2.2 s | 8 s |
| path_resolution | 55.3 s (solvers of 2016) | 1.4 to 2.3 s | 7 to 10 s |
| alpha_beta | 0.49 s | 0.09 s | 0.13 s |
| log_sum_exp | 81 s | 0.62 s | 2.1 s |
| aqueue | 0.08 s | 0.46 s, 0.05 s again | 1.2 s |
| anagrammi | 4.43 s | 0.14 s | 0.13 s |
| my_cosine | 0.25 s | 0.03 s | 0.04 s |
| hoare (algo63, 64, 65) | not on the page | 0.31 s | 0.92 s |

| 21 Why3 programs | Why3 | odin-prover |
|---|---|---|
| clauses that only help a proof | 196 | 115 |
| all clauses and definitions | 464 | 387 |

The newest ports, where every keyword counts (`requires`, `ensures`, `invariant`, `variant` or `decreases`, `assert`, `writes`, lemmas and axioms):

| | Why3 | odin-prover |
|---|---|---|
| algo63, algo64, algo65 | 36, 15, 18 | 4, 2, 4 |
| alpha_beta | 18 | 6 |
| binary heaps | 33 lemmas, 4 axioms | 1 lemma |
| log_sum_exp | 161 | 24 |
| aqueue | 9 | 11 |
| anagrammi | 8 | 3 |
| ewd673 | 2 | 0 |
| my_cosine | 10 | 2 |

multiprecision can't be compared like that, because Why3's procedures come in more variants. Adding has 212 clauses there in 622 lines. Here 19 procedures for adding, subtracting,
multiplying and dividing have 49 with the two lemmas, and one of them is an invariant.

log_sum_exp isn't quite the same theorem: Why3 proves it for any precision and any `exp` with a known error, odin-prover for `f64` and `core:math`.

path_resolution goes the other way: 31 helper clauses against 20. But Why3 needs 50 steps by hand there, which aren't counted.

## What was built, in order

1. The parser for clauses and the connection to Z3, then sorting: insertion, selection, merge and quick sort, on arrays and lists.
2. Whole directories, times, examples, and the bigger ports: prover, path_resolution, sudoku, colis, symbolic.
3. Proofs in several processes, the cache, `.odin-prover` files, bits (esterel).
4. Automatic lemmas and induction, packages as in Odin, axioms (f_puzzle), sudoku2.
5. Overloading, built-in preds, `collections/`, twoSum, balance, register allocation, unions.
6. Advent of Code days 1 to 25, better explanations, AVL trees with generics.
7. Hoare's algorithms 63 to 65, alpha-beta pruning, and reals and floats for log-sum-exp.
8. The amortized queue again, a part of multiprecision, ewd673, anagrammi and my_cosine. For them: products of whole numbers, parts of slices, exact calculations in clauses, lemmas that a
   procedure asks for. Then the memory and the [tools](#tools).

The compression in step 5 went from 13,651 to 12,681 lines, 7 % instead of the 20 % that were the aim. Step 6 added more than that again.

## The last round

**One induction.** There was a case for lists, one for numbers, one for pairs. Now there is one rule: the claim may be used for everything that is smaller by the `decreases`, and the pred says for which arguments. Steps
of two, halves, two arguments that change places and "for all other slices of this length" are the same code.

**30 ports:** array_of_list, base64, bellman_ford, binary_sort, binary_sqrt, binary_multiplication, binary_search, binomial (with the table), binomial_heap, bit_fields, mjrty, braun_trees, bresenham, tree_of_list, and the 15
next ones of the gallery:

| | Proved | First time | Invariants | `use`, `assert`, `decreases` |
|---|---|---|---|---|
| combinators | 11 | 2.2 s | 0 | 2 |
| all_distinct | 1 | 0.1 s | 1 | 0 |
| dyck | 4 | 0.1 s | 0 | 1 |
| ring_buffer | 3 | 0.1 s | 0 | 0 |
| coincidence_count | 2 | 0.4 s | 1 | 0 |
| coincidence_count_list | 2 | 0.1 s | 0 | 0 |
| word_common_factor | 2 | 1.0 s | 0 | 1 |
| tree_height | 7 | 1.0 s | 2 | 5 |
| queens | 5 | 4.1 s | 2 | 2 |
| conjugate | 1 | 0.1 s | 1 | 0 |
| bitcount | 8 | 1.3 s | 0 | 0 |
| cursor_examples | 9 | 0.3 s | 2 | 0 |
| dfs | 4 | 0.1 s | 0 | 1 |
| flag | 1 | 0.6 s | 1 | 0 |
| flag2 | 2 | 1.9 s | 2 | 0 |

Each has an `examples.odin` that runs in real Odin, and was tried with `-mutate`. The mistakes that nobody notices make no difference; the `FRICTIONS.md` files say why.

**What works now and didn't before:** loops over a `bit_set`, over a part of a slice, `#reverse` and labels; substrings; `intrinsics.count_ones` in clauses; structs that are changed through a pointer; `assert(pop(&r) == x)`;
generic procedures for `^List($T)`.

**Messages.** A typo in a name, a field, a clause, an option, a file or in `-only` is answered with "did you mean". `-stable` alone means 5 times, and an option without its number says so. Before, a file that doesn't
exist was only "nothing to prove".

**Less code.** The aim was 10 %. Before the 15 new ports it was 8.0 % fewer lines and 7.5 % fewer characters. What the ports needed was added after that, so now it is 5.7 % and 4.3 %.

## How far it can be trusted

- **Broken on purpose.** About 1,700 small mistakes in the code of `test/`. The ones that are still proved were read one by one. That is how the mistake with recursive functions was found.
- **Counterexamples in real Odin.** 80 procedures with a random mistake, with the final version: 77 examples could be tried, and all 77 do in real Odin what odin-prover says. The others are about
  invariants or a broken `requires`, which a running program doesn't show.
- **Luck.** `value_at` in avl isn't proved with every random seed. `fill` in queens took 1 to 9 s with other seeds, and 29 s once when everything else ran at the same time. For a few other proofs the time depends on them: `in_two_parts` in path_resolution takes 0.2 s or 7.6 s.
- **Checked with samples:** the errors of `exp`, `ln`, `log2` and `sqrt` that are trusted, with 40,000 numbers each, and every line that is used above or below them.
- **Trusted, not proved:** `slice.sort_by` (two versions, about 3,000 lines), `split` and `run_builtin` in colis, and `is_possible` in symbolic, which asks Z3. Supposed: the axioms of f_puzzle and prover.
- **Also relied on:** Z3, odin-prover's own translation, and that no slice has more than 2^60 elements.
- **My own mistakes.** The first version of the memory proved wrong code: an invariant that wasn't true anymore was still used. `-mutate` showed it within a minute. Now odin-prover
  checks at the end that every invariant it used has a proof. For 513 small mistakes in 14 ports the
  result was compared with and without the memory: it never proved anything that isn't right.
- **A wrong clause can be proved.** Advent day 22 was proved and still wrong, because its clause had the same mistake as the code. Running examples found it.

## What is missing

- maps, loops over runes
- examples for floats, and floats that get too big
- slices inside of structs, `==` for structs with arrays, `b := a` for slices, assigning to an array parameter
- `&c.a`, and a change behind a pointer in a struct (`node.next.value = x`): only a `^Struct` parameter can change, and only for the variable that the caller gives
- enums with given numbers

Not proved in `test/`: `test.odin`, which is wrong, `twoSum`, which overflows for big numbers, and `bubble_sort` in `why3/bbsort_permut.odin`, which needs three invariants.

## What to do next

1. The first proof of something new. It takes four times as long as the next one, because most attempts fail.
2. Slices inside of structs. odin-prover has to know then which structs share one.
3. Maps, because most of the Advent days would use them in normal Odin code.

## Try it

```bash
./odin-prover test
```

| Option | |
|---|---|
| `-inferred` | the invariants that were found |
| `-hints` | clauses that a proof doesn't need |
| `-only:a,b` | only these procedures |
| `-watch` | again after every change |
| `-attempts`, `-checks`, `-times` | where the time goes |
| `-seed:N` | other random numbers: does it only work by luck? |
| `-no-cache` | prove everything as if it was the first time |
| `-again` | prove everything again, but begin with what has worked |
| `-ask`, `-mutate`, `-stable`, `-json` | see [Tools](#tools) |

Notes on what was in the way are in the `FRICTIONS.md` files, for example for [Advent of Code](test/advent/FRICTIONS.md),
[registers](test/toccata/registers/FRICTIONS.md), [AVL trees](test/toccata/avl/FRICTIONS.md), [Hoare's algorithms](test/toccata/hoare/FRICTIONS.md),
[alpha-beta](test/toccata/alpha_beta/FRICTIONS.md), [log-sum-exp](test/toccata/log_sum_exp/FRICTIONS.md), [the queue](test/toccata/aqueue/FRICTIONS.md), [bignum](test/toccata/bignum/FRICTIONS.md), [binary heaps](test/toccata/binary_heaps/FRICTIONS.md),
[multiprecision](test/toccata/multiprecision/FRICTIONS.md) and [three small ones](test/toccata/anagrammi/FRICTIONS.md).
