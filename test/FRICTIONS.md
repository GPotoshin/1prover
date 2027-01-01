# The files in test/

`twoSum` looks for the other number in a map. Odin's `+` wraps, and the contract is about that sum, so `[min(int), min(int), 0]` with target 0 has an answer. The first version sorted and used two
indices, and returned `[0, 0]` for that input. 1prover showed it.

`max` in `test.odin` was wrong on purpose for a long time: it promised that the larger number is always the first one. That claim is in `checks/check_reporting.py` now, where the right answer is *wrong*.
