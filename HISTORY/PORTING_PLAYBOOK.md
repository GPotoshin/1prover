# How to port a program

From Why3, LeetCode, `core:` or anywhere else, so that the proof says something in the end.

## 1. What is it about?

One sentence: "`binary_search` gives an index where `target` is, or a negative number if it isn't there". A port with a weaker contract than that makes the tests worse, and somebody will believe it later.

- The algorithm of the original, not a simpler one. If something had to change, the comment at the top says what and why.
- Exact integers stay exact: `Zahl` in the clauses, and a `requires` for the code if it may overflow.
- The name of the original and its address. For Why3 that is `https://raw.githubusercontent.com/AdaCore/why3/master/examples/<name>.mlw`.
- Nothing is copied from a puzzle, neither its text nor its input.

## 2. First it runs

```sh
odin run test/toccata/gcd -out:/tmp/gcd
```

`<name>.odin` has the code and its clauses, and `examples.odin` a `main` with some small inputs and `assert`. Small ones: three examples once calculated so long that nobody saw them end.

## 3. Then the clauses

- `requires` for what the caller has to take care of, `ensures` for the result, and nothing else for now.
- An invariant goes directly above its `for`. One line lower and 1prover says that there is no loop below.
- If the same long formula comes twice, it's a `pred`. A value is a `func`. Names are whole words, because they come back in the messages.
- Every slice that is written to needs `is_disjoint` from the others that are used.
- A trusted clause is an assumption that nobody checks. It needs a reason in a comment, and is never there to make something green.

## 4. What does it say?

| | |
|---|---|
| `WRONG` | There is an input that breaks it, and it's printed. The clause is wrong more often than the code. If the mistake is interesting, it belongs to `test/wrong` |
| `NOT PROVED` | A fact is missing, or it's too hard. Look at `-show:invariants`, then try a smaller procedure, a lemma, and an invariant at last |
| `NOT VERIFIED` | 1prover doesn't know something. Write it down with the smallest example |
| proved, at once | Be suspicious. Is there an input that fits the `requires` at all? Does the contract say anything? |

```sh
./1prover test/toccata/gcd -all
./1prover test/toccata/gcd -audit:mutations
./1prover test/toccata/gcd -audit:hints
```

The second one makes mistakes in the code, and lists those that the contract doesn't notice. The third one lists clauses that can go. Take them out one after the other and look at the time.

## 5. What stays

- `FRICTIONS.md` with what it is, how it is proved, and what was in the way. `python3 test/verdicts.py --only test/toccata/gcd --accept` adds what is still open.
- A false claim in `test/wrong`, with a name that ends with `_wrong`, if the port needed something new from 1prover.
- No logs, no second version, no script.
