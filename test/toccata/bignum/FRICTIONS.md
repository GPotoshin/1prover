# What was in the way

Notes from porting [bignum](https://toccata.gitlabpages.inria.fr/toccata/gallery/bignum.en.html): addition of numbers that are lists of digits. The code and its clauses were proved
at the first try, 4 of 4. It takes 1.5 s.

- **The base is a parameter.** In the original it is a constant that is only known to be more than 1. Two digits and a carry have to fit into an `int`, so here it is at most `1 << 62`.
- **One lemma more than the original:** there is only one way to write a number (`only_one_way`). The original says that only in words. It needed `same_digit`, because Z3 doesn't
  find by itself that `d + base * v == e + base * w` leaves only one possibility.
- **My own mistake:** at first the lemma said `a == b`. odin-prover didn't prove it, and it's wrong: two lists with the same digits are at two addresses, and Odin compares those.
  The message only said `UNKNOWN`. For a smaller lemma it showed the example with two equal lists at once.

## Search with a 5,000 ms budget on 28 December

Both `add_digit` and `add_with_carry` must establish `is_valid(result, base)`.
The top-level `add` depends on the carry case. These are representation
obligations in addition to the arithmetic identity.
