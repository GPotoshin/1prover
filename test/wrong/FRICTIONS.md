# Negative controls

These 246 contracts deliberately make false claims. A counterexample is the
strongest answer. An inconclusive search or an unsupported feature must also
stay out of the proved set. `make wrong` checks the inventory by source file
and name in three modes, with the defaults, without examples, and without
examples or automatic lemmas. A missing result, a timeout or a proof of a
false claim fails the check. The unannotated `check_status_wrong` runs native
assertions and has no proposition of its own.

The helper lemmas `is_there` and `none_is_less` in `strings.odin` can depend on
`down_wrong`, which is deliberately false. When that dependency fails, both
helpers must remain unproved. They are reported separately from the negative
controls. Disabling automatic lemmas can leave other helpers without their
induction steps.
