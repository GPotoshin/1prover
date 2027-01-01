# `test/reals`: exact numbers in the clauses

- `reals.odin`: what `#Real` and `@Verif @Real` can say about code that rounds. All of it is proved without a condition, except for trusting `math.sqrt`.
- `only_numbers.odin`: where the result says "if no float is NaN or infinite", and what takes that away.

What must not be proved is in [../wrong/reals](../wrong/reals/reals.odin). Larger examples are in [../boldo](../boldo/README.md) and [../toccata/log_sum_exp](../toccata/log_sum_exp/log_sum_exp.odin).
