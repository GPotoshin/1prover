package logicgallery

/*
Concrete model of the gallery's Bool / BoolImplementation theory.

Why3 leaves t abstract, with bot, top, and the operations /\,\/, ->*, neg. Here t is bool:
bot is false, top is true, and the operations are Odin's boolean operators. This preserves the
laws the gallery uses while giving odin-prover concrete formulas it can reason about.
*/

// @Verif ensures result == (left && right)
and_bool :: proc(left, right: bool) -> bool { return left && right }

// @Verif ensures result == (left || right)
or_bool :: proc(left, right: bool) -> bool { return left || right }

// @Verif ensures result == (!left || right)
implication_bool :: proc(left, right: bool) -> bool { return !left || right }

// @Verif ensures result == !value
negate_bool :: proc(value: bool) -> bool { return !value }

/* @Verif
and_is_commutative :: lemma(left, right: bool) { ensures (left && right) == (right && left) }
or_is_commutative :: lemma(left, right: bool) { ensures (left || right) == (right || left) }
and_has_neutral :: lemma(value: bool) { ensures (value && true) == value }
or_has_neutral :: lemma(value: bool) { ensures (value || false) == value }
negation_is_involutive :: lemma(value: bool) { ensures !(!value) == value }
*/
