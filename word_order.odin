package main

import "core:odin/tokenizer"
import "core:slice"
import "z3"

// A proof attempt for inequalities about wide signed words. Assign each
// ground word an integer. Every concrete execution is a model of this
// relaxation by choosing the signed value of each word. Unknown arithmetic
// may have extra models, so only an UNSAT answer can settle a check.
Checked_Word :: struct {
	op: tokenizer.Token_Kind,
	x, y, low: Term,
}

Word_Order :: struct {
	compares_signed_words: bool, // wide inequalities need no explicit Zahl cast
	signed_words: map[Term]Term, // signed BV-to-integer conversions
	checked_words: map[Term]Checked_Word, // indexed by the overflow flag
}

word_order_formula :: proc(formula: Term) -> Term {
	word_sort := z3.mk_bv_sort(z3_context, 128)
	numbers: map[Term]Term
	number :: proc(numbers: ^map[Term]Term, word: Term) -> Term {
		// Collapse array reads at known indices and projections of freshly
		// constructed records before assigning a name to the word.
		word := simplified(word)
		if known, ok := numbers^[word]; ok do return known
		n: Term
		if ast_kind(word) == .NUMERAL_AST || is_operation(word, z3.OP_INT2BV) && ast_kind(argument(word, 0)) == .NUMERAL_AST {
			n = simplified(z3.mk_bv2int(z3_context, word, true))
		} else {
			n = fresh_constant("signed", int_sort)
		}
		numbers^[word] = n
		return n
	}
	swaps: Swaps
	facts := true_formula
	used := false
	parts := slice.to_dynamic(subterms(formula))
	seen: map[Term]bool
	for i := 0; i < len(parts); i += 1 {
		part := parts[i]
		if seen[part] do continue
		seen[part] = true
		if ast_kind(part) == .QUANTIFIER_AST {
			append(&parts, ..subterms(body_of(part)))
			continue
		}
		if word, known := verifier.signed_words[part]; known && !is_open(word) {
			swap(&swaps, part, number(&numbers, word))
			used = true
		} else if operation, known := verifier.checked_words[part]; known && !is_open(part) {
			// Leave the flag arbitrary. When it is false the low word
			// represents the exact result, including for negative inputs.
			overflow := fresh_constant("overflow", bool_sort)
			swap(&swaps, part, overflow)
			x, y := number(&numbers, operation.x), number(&numbers, operation.y)
			low := number(&numbers, operation.low)
			exact: Term
			#partial switch operation.op {
			case .Add: exact = add(x, y)
			case .Sub: exact = sub(x, y)
			case .Mul: exact = multiply(x, y)
			case: return nil
			}
			facts = and(facts, implies(not(overflow), equal(low, exact)))
		} else if is_operation(part, z3.OP_ITE) && sort_in(part) == word_sort && !is_open(part) {
			x, y := number(&numbers, argument(part, 1)), number(&numbers, argument(part, 2))
			facts = and(facts, equal(number(&numbers, part), if_then_else(argument(part, 0), x, y)))
		} else if is_application(part) && sort_in(part) == word_sort && argument_count(part) == 2 && !is_open(part) {
			a, b := argument(part, 0), argument(part, 1)
			if sort_in(a) != word_sort || sort_in(b) != word_sort do continue
			plus := part == z3.mk_bvadd(z3_context, a, b)
			if !plus && part != z3.mk_bvsub(z3_context, a, b) do continue
			// A sum or difference of two signed words can wrap at most
			// once. Form the modulus in mathematical integers.
			x, y := number(&numbers, a), number(&numbers, b)
			exact := add(x, y) if plus else sub(x, y)
			lo, hi := big_number(min(i128)), big_number(max(i128))
			modulus := sub(int_const(0), add(lo, lo))
			wrapped := if_then_else(less(exact, lo), add(exact, modulus),
				if_then_else(less(hi, exact), sub(exact, modulus), exact))
			facts = and(facts, equal(number(&numbers, part), wrapped))
		} else if is_application(part) && sort_in(part) == bool_sort && argument_count(part) == 2 {
			a, b := argument(part, 0), argument(part, 1)
			if sort_in(a) != word_sort || sort_in(b) != word_sort || is_open(part) do continue
			if is_operation(part, z3.OP_EQ) {
				swap(&swaps, part, equal(number(&numbers, a), number(&numbers, b)))
			} else if part == z3.mk_bvslt(z3_context, a, b) {
				used = true
				swap(&swaps, part, less(number(&numbers, a), number(&numbers, b)))
			}
		}
	}
	if !used do return nil
	for _, n in numbers {
		facts = and(facts, and(at_most(big_number(min(i128)), n), at_most(n, big_number(max(i128)))))
	}
	return swapped(and(facts, formula), swaps)
}
