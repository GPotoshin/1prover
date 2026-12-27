package main

import "core:fmt"
import "core:slice"
import "core:strings"

/*
Which equations are true for all numbers that were seen at a loop? With enough samples nobody has to guess: every number, every product of
two of them and 1 is a column, and each sample is a row. What multiplies the columns so that every row becomes 0 is an equation, and
elimination finds all of them. As in "Counterexample-driven invariants" of NumInv and DIG, but only for degree 2.

It calculates modulo a prime number, so nothing gets rounded or too large, and only takes what has small factors.
*/
NUMBERS_IN_SAMPLES :: 8
MOST_LOOPS_WITH_SAMPLES :: 16

Samples :: struct { // the same as FF_Samples in running/support.odin
	count: int,
	rows: [400][NUMBERS_IN_SAMPLES]i64,
}

MOST_FACTOR :: 16
PRIME :: 2305843009213693951 // 2^61 - 1

equations :: proc(names: []string, samples: [][NUMBERS_IN_SAMPLES]i64) -> []string {
	Column :: struct { a, b: int } // the product of two numbers, -1 is 1
	found: [dynamic]string
	// First without products, because an equation is simpler without them. A number that the others say is left out of the products then.
	is_said: [NUMBERS_IN_SAMPLES]bool
	for has_products in ([2]bool{false, true}) {
		columns: [dynamic]Column
		if has_products do #reverse for _, i in names do for j in i..<len(names) do if !is_said[i] && !is_said[j] do append(&columns, Column{i, j})
		for _, i in names do if !is_said[i] || !has_products do append(&columns, Column{i, -1})
		append(&columns, Column{-1, -1})
		if len(samples) < len(columns) + 8 do break
		rows := make([][]u128, len(samples), context.temp_allocator)
		for &row, i in rows {
			row = make([]u128, len(columns), context.temp_allocator)
			for column, j in columns {
				value: i128 = 1
				if column.a >= 0 do value *= i128(samples[i][column.a])
				if column.b >= 0 do value *= i128(samples[i][column.b])
				row[j] = u128(value %% PRIME)
			}
		}
		pivots := make([]int, len(columns), context.temp_allocator) // the row + 1
		done := 0
		for column in 0..<len(columns) {
			best := -1
			for row in done..<len(rows) do if rows[row][column] != 0 { best = row; break }
			if best < 0 do continue
			slice.swap(rows, done, best)
			inverse := power_modulo(rows[done][column], PRIME - 2)
			for &x in rows[done] do x = x * inverse % PRIME
			for row, i in rows do if i != done && row[column] != 0 {
				factor := PRIME - row[column]
				for &x, j in row do x = (x + factor * rows[done][j]) % PRIME
			}
			done += 1
			pivots[column] = done
		}
		for free in 0..<len(columns) do if pivots[free] == 0 {
			factors := make([]i64, len(columns), context.temp_allocator)
			is_simple := false
			scales: for scale in i64(1)..=4 {
				is_simple = true
				factors[free] = scale
				for column in 0..<len(columns) do if pivots[column] > 0 {
					x := i128((PRIME - rows[pivots[column]-1][free]) % PRIME * u128(scale) % PRIME)
					if x > PRIME / 2 do x -= PRIME
					factors[column] = i64(x) if abs(x) <= MOST_FACTOR else 0
					is_simple &&= abs(x) <= MOST_FACTOR
				}
				if is_simple do break scales
			}
			if !is_simple do continue
			has_product, terms := false, 0
			for factor, j in factors do if factor != 0 {
				terms += 1
				has_product ||= columns[j].b >= 0
			}
			if terms < 2 && columns[free].a < 0 || terms > 7 || has_products && !has_product do continue
			if !has_products do for factor, j in factors do if abs(factor) == 1 && columns[j].a >= 0 && !is_said[columns[j].a] {
				is_said[columns[j].a] = true
				break
			}
			sides: [2]strings.Builder
			for factor, j in factors do if factor != 0 {
				side := &sides[0 if factor > 0 else 1]
				if len(side.buf) > 0 do strings.write_string(side, " + ")
				column := columns[j]
				if abs(factor) != 1 || column.a < 0 do fmt.sbprintf(side, "%d", abs(factor))
				if abs(factor) != 1 && column.a >= 0 do strings.write_string(side, " * ")
				// The numbers that were declared last come first in names, but x * y is what a person would write.
				if column.b >= 0 do fmt.sbprintf(side, "Zahl(%s) * %s", names[column.b], names[column.a])
				else if column.a >= 0 do fmt.sbprintf(side, "Zahl(%s)", names[column.a])
			}
			for &side in sides do if len(side.buf) == 0 do strings.write_string(&side, "0")
			append(&found, fmt.aprintf("%s == %s", strings.to_string(sides[0]), strings.to_string(sides[1])))
		}
	}
	return found[:]
}

power_modulo :: proc(x: u128, exponent: u128) -> u128 {
	// Reduce before squaring so both factors are below 2^61 even for a full-width input.
	result, x, exponent := u128(1), x % PRIME, exponent
	for ; exponent > 0; exponent /= 2 {
		if exponent % 2 == 1 do result = result * x % PRIME
		x = x * x % PRIME
	}
	return result
}
