# Where the time goes

The goal is one second for 1000 lines of Odin. A first proof of everything in `test/` (without `test/wrong`) is at 24, and the next one only reads the cache.

## On 1 January 2027

242 files and folders with 29,555 lines, an Apple M1 with 8 cores, two of them at a time with four attempts each, at most 20 seconds of work for a theorem, nothing known from before:

| | How many | Median | 90 % | 99 % | Longest | Together |
|---|---:|---:|---:|---:|---:|---:|
| proved | 1,777 | 76 ms | 1.3 s | 8.2 s | 31.2 s | 986 s |
| not proved | 70 | 20.0 s | 35.0 s | 59.5 s | 59.5 s | 1,269 s |

- **What fails is more expensive than everything that works.** 70 theorems use more time than the 1,777 others, and always up to their limit. `-budget:3s` takes most of that away, and the
  proofs that need longer are one in twenty.
- Finding and reading the files doesn't count.
- The slowest proofs: `compare` in `add`, `compile_condition` in `double_wp`, `fill` in `queens`, `mul` in `kleene_algebra`, `query` in `fenwick`.

`-show:timings` prints the same for one run, and its last line has the seconds for 1000 lines. Adding easy lines makes that number better and a hard theorem makes it worse, so look at single theorems too.

## What made it faster

- **Work that was done twice.** The paths of files were resolved thousands of times, the same formula was built for every attempt.
- **One queue for all attempts**, with short turns. What needs 50 ms doesn't wait for what needs 20 s.
- **The cache**, with the way in which something was proved. A proof that has to be done again begins with that.
- **Small lemmas.** `count_equal_write` takes 9 ms, and the loop that uses it no longer looks for it.
- **Bits for sets.** Which procedure reaches which, for 2,000 procedures: 2 seconds instead of no end.

## What didn't

- Smaller structs and other layouts, see [WHAT_DID_NOT_WORK.md](WHAT_DID_NOT_WORK.md).
- More time for everything, and more processes than cores.
- **The network that orders the strategies.** In December 328 checks took 0.48 s longer with it, and were 1.04 s faster without. A later comparison found no difference that could be measured. So there is no claim that it
  helps with speed.

## How to measure

- Nothing else may run, and `-cache:refresh` with a fresh `HOME`, or the last run helps this one.
- Compare all of `test/`. Another name for one variable can change a single theorem by a factor of ten, and below 5 % it's noise.
- `make release` first. A debug build is slower, and `make` only builds one of them.
