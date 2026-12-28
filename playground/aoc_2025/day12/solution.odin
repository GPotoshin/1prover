package aoc_2025_day12

import "core:strconv"
import "core:strings"

// AoC 2025 Day 12, Christmas Tree Farm.
//
// Official part 1 statement: https://adventofcode.com/2025/day/12
// Public references used for the part 2 statement and the input-specific area
// discussion:
//   https://baerentsen.space/aoc-2025-day-12/
//   https://todd.ginsberg.com/post/advent-of-code/2025/day12/
//
// Part 2 is only the final star appearing above the tree; it adds no computational
// problem.  This package implements the actual part 1 packing question.  In
// particular, total area is a necessary condition only: the official third
// sample region has enough area but cannot be packed.

Shape :: struct {
	rows: []string,
	width: int,
	height: int,
	area: int,
}

Region :: struct {
	width: int,
	height: int,
	counts: []int,
}

Puzzle :: struct {
	shapes: []Shape,
	regions: []Region,
}

free_puzzle :: proc(p: ^Puzzle) {
	for shape in p.shapes do delete(shape.rows)
	delete(p.shapes)
	for region in p.regions do delete(region.counts)
	delete(p.regions)
	p^ = {}
}

// Parse the standard AoC layout: shape blocks separated by blank lines, followed
// by one block of region lines.  Shape indices are the consecutive indices used
// by the puzzle format, and region counts follow that same order.
parse_puzzle :: proc(input: string) -> (p: Puzzle, ok: bool) {
	p = {}
	completed := false
	defer {
		if !completed do free_puzzle(&p)
	}

	clean := strings.trim(input, " \t\r\n")
	if len(clean) == 0 do return p, false
	blocks := strings.split(clean, "\n\n")
	defer delete(blocks)
	if len(blocks) < 2 do return p, false

	shape_block_count := len(blocks) - 1
	p.shapes = make([]Shape, shape_block_count)
	for i in 0..<shape_block_count do p.shapes[i] = {}

	region_lines := strings.split(blocks[len(blocks) - 1], "\n")
	defer delete(region_lines)
	p.regions = make([]Region, len(region_lines))
	for i in 0..<len(region_lines) do p.regions[i] = {}

	for i in 0..<shape_block_count {
		lines := strings.split(blocks[i], "\n")
		defer delete(lines)
		if len(lines) < 2 do return p, false
		header := strings.trim(lines[0], " \t\r")
		colon := strings.index(header, ":")
		if colon < 0 do return p, false
		index, index_ok := strconv.parse_int(strings.trim(header[:colon], " \t"))
		if !index_ok || index != i do return p, false

		rows := lines[1:]
		if len(rows) == 0 do return p, false
		width := len(rows[0])
		if width == 0 do return p, false
		shape := &p.shapes[i]
		shape.rows = make([]string, len(rows))
		shape.width = width
		shape.height = len(rows)
		shape.area = 0
		for y in 0..<len(rows) {
			row := strings.trim(rows[y], "\r")
			if len(row) != width do return p, false
			shape.rows[y] = row
			for x in 0..<width {
				cell := row[x]
				if cell == '#' {
					shape.area += 1
				} else if cell != '.' do return p, false
			}
		}
	}

	for i in 0..<len(region_lines) {
		line := strings.trim(region_lines[i], " \t\r")
		if len(line) == 0 do return p, false
		colon := strings.index(line, ":")
		if colon < 0 do return p, false
		dimensions := strings.trim(line[:colon], " \t")
		x := strings.index(dimensions, "x")
		if x <= 0 do return p, false
		width, width_ok := strconv.parse_int(dimensions[:x])
		height, height_ok := strconv.parse_int(dimensions[x + 1:])
		if !width_ok || !height_ok || width <= 0 || height <= 0 do return p, false

		fields := strings.fields(line[colon + 1:])
		defer delete(fields)
		if len(fields) != len(p.shapes) do return p, false
		counts := make([]int, len(fields))
		for j in 0..<len(fields) {
			value, value_ok := strconv.parse_int(fields[j])
			if !value_ok || value < 0 do return p, false
			counts[j] = value
		}
		p.regions[i].width = width
		p.regions[i].height = height
		p.regions[i].counts = counts
	}

	completed = true
	return p, true
}

// Return the dimensions after one of the eight dihedral orientations.  The
// first four are rotations; the last four add a horizontal flip before rotating.
orientation_dimensions :: proc(s: Shape, orientation: int) -> (w, h: int) {
	w, h = s.width, s.height
	for _ in 0..<(orientation % 4) do w, h = h, w
	return
}

// Map a cell in the original row-major shape to its oriented coordinates.
transform_cell :: proc(s: Shape, orientation, x, y: int) -> (tx, ty: int) {
	tx, ty = x, y
	w, h := s.width, s.height
	if orientation >= 4 do tx = w - 1 - tx
	for _ in 0..<(orientation % 4) {
		old_w := w
		tx, ty = h - 1 - ty, tx
		w, h = h, old_w
	}
	return
}

/* @Verif
requires 0 <= count && 0 <= area
requires Zahl(count) * Zahl(area) <= 9_223_372_036_854_775_807
ensures result >= 0
ensures Zahl(result) == Zahl(count) * Zahl(area)
*/
present_area :: proc(count, area: int) -> (result: i64) {
	result = i64(count) * i64(area)
	return
}

/* @Verif
requires 0 <= region_area && 0 <= needed
ensures result == (needed <= region_area)
*/
area_fits :: proc(region_area, needed: i64) -> (result: bool) {
	result = needed <= region_area
	return
}

required_area :: proc(shapes: []Shape, region: Region) -> i64 {
	total: i64
	for i in 0..<len(shapes) do total += present_area(region.counts[i], shapes[i].area)
	return total
}

can_place :: proc(
	s: Shape,
	orientation: int,
	left, top: int,
	region: Region,
	occupied: []bool,
) -> bool {
	w, h := orientation_dimensions(s, orientation)
	if left < 0 || top < 0 || left + w > region.width || top + h > region.height do return false
	for y in 0..<s.height {
		for x in 0..<s.width {
			if s.rows[y][x] != '#' do continue
			tx, ty := transform_cell(s, orientation, x, y)
			gx, gy := left + tx, top + ty
			if occupied[gy * region.width + gx] do return false
		}
	}
	return true
}

set_placement :: proc(
	s: Shape,
	orientation: int,
	left, top: int,
	region: Region,
	occupied: []bool,
	value: bool,
) {
	for y in 0..<s.height {
		for x in 0..<s.width {
			if s.rows[y][x] != '#' do continue
			tx, ty := transform_cell(s, orientation, x, y)
			occupied[(top + ty) * region.width + left + tx] = value
		}
	}
}

// Count every legal placement of one remaining shape type.  Keeping this as a
// separate scan lets the search use the most constrained shape next.
count_placements :: proc(shapes: []Shape, region: Region, occupied: []bool, shape_index: int) -> int {
	shape := shapes[shape_index]
	total := 0
	for orientation in 0..<8 {
		w, h := orientation_dimensions(shape, orientation)
		if w > region.width || h > region.height do continue
		for top in 0..<(region.height - h + 1) {
			for left in 0..<(region.width - w + 1) {
				if can_place(shape, orientation, left, top, region, occupied) do total += 1
			}
		}
	}
	return total
}

// Exact backtracking search with a most-constrained-shape heuristic.  A shape
// type with no legal placement makes the branch impossible.  Otherwise every
// legal placement of the selected type is tried; unused grid cells need no
// special branch because presents are placed directly rather than required to
// cover a particular cell.  This procedure is executable-only: its recursive
// grid-state contract is intentionally not claimed as a fafnir proof.
pack_search :: proc(shapes: []Shape, region: Region, occupied: []bool, remaining: []int) -> bool {
	presents_left := 0
	needed: i64
	for i in 0..<len(shapes) {
		presents_left += remaining[i]
		needed += present_area(remaining[i], shapes[i].area)
	}
	if presents_left == 0 do return true

	empty_cells := 0
	for value in occupied {
		if !value do empty_cells += 1
	}
	if !area_fits(i64(empty_cells), needed) do return false

	best_shape := -1
	best_options := 0
	for i in 0..<len(shapes) {
		if remaining[i] == 0 do continue
		options := count_placements(shapes, region, occupied, i)
		if options == 0 do return false
		if best_shape < 0 || options < best_options {
			best_shape = i
			best_options = options
		}
	}
	if best_shape < 0 do return true

	shape := shapes[best_shape]
	for orientation in 0..<8 {
		w, h := orientation_dimensions(shape, orientation)
		if w > region.width || h > region.height do continue
		for top in 0..<(region.height - h + 1) {
			for left in 0..<(region.width - w + 1) {
				if !can_place(shape, orientation, left, top, region, occupied) do continue
				set_placement(shape, orientation, left, top, region, occupied, true)
				remaining[best_shape] -= 1
				found := pack_search(shapes, region, occupied, remaining)
				remaining[best_shape] += 1
				set_placement(shape, orientation, left, top, region, occupied, false)
				if found do return true
			}
		}
	}
	return false
}

Placement :: struct {
	mask: u64,
}

popcount_u64 :: proc(value: u64) -> int {
	v := value
	result := 0
	for v != 0 {
		v &= v - 1
		result += 1
	}
	return result
}

// Build all distinct occupied-cell masks for each shape.  Items are grouped by
// shape and offsets delimit each group.  Deduplication is important for symmetric
// shapes: repeated orientations must not multiply the search tree.
build_placements :: proc(shapes: []Shape, region: Region) -> (items: [dynamic]Placement, offsets: []int) {
	items = make([dynamic]Placement, 0)
	offsets = make([]int, len(shapes) + 1)
	for i in 0..<len(shapes) {
		offsets[i] = len(items)
		shape := shapes[i]
		for orientation in 0..<8 {
			w, h := orientation_dimensions(shape, orientation)
			if w > region.width || h > region.height do continue
			for top in 0..<(region.height - h + 1) {
				for left in 0..<(region.width - w + 1) {
					mask := u64(0)
					for y in 0..<shape.height {
						for x in 0..<shape.width {
							if shape.rows[y][x] != '#' do continue
							tx, ty := transform_cell(shape, orientation, x, y)
							index := (top + ty) * region.width + left + tx
							mask |= u64(1) << uint(index)
						}
					}
					duplicate := false
					for prior in items[offsets[i]:] {
						if prior.mask == mask do duplicate = true
					}
					if !duplicate do append(&items, Placement{mask = mask})
				}
			}
		}
		offsets[i + 1] = len(items)
	}
	return
}

// Bitboard counterpart of pack_search for grids of at most 64 cells.  It has
// exactly the same MRV and area-pruning rules, but placement generation and
// overlap checks are integer operations rather than repeated grid scans.
bit_pack_search :: proc(
	shapes: []Shape,
	region: Region,
	placements: []Placement,
	offsets: []int,
	occupied: u64,
	remaining: []int,
) -> bool {
	presents_left := 0
	needed: i64
	for i in 0..<len(shapes) {
		presents_left += remaining[i]
		needed += present_area(remaining[i], shapes[i].area)
	}
	if presents_left == 0 do return true

	empty_cells := region.width * region.height - popcount_u64(occupied)
	if !area_fits(i64(empty_cells), needed) do return false

	best_shape := -1
	best_options := 0
	for i in 0..<len(shapes) {
		if remaining[i] == 0 do continue
		options := 0
		for placement in placements[offsets[i]:offsets[i + 1]] {
			if placement.mask & occupied == 0 do options += 1
		}
		if options == 0 do return false
		if best_shape < 0 || options < best_options {
			best_shape = i
			best_options = options
		}
	}
	if best_shape < 0 do return true

	for placement in placements[offsets[best_shape]:offsets[best_shape + 1]] {
		if placement.mask & occupied != 0 do continue
		remaining[best_shape] -= 1
		found := bit_pack_search(shapes, region, placements, offsets, occupied | placement.mask, remaining)
		remaining[best_shape] += 1
		if found do return true
	}
	return false
}

region_can_fit_bits :: proc(shapes: []Shape, region: Region) -> bool {
	placements, offsets := build_placements(shapes, region)
	defer delete(placements)
	defer delete(offsets)
	remaining := make([]int, len(region.counts))
	defer delete(remaining)
	for i in 0..<len(remaining) do remaining[i] = region.counts[i]
	return bit_pack_search(shapes, region, placements[:], offsets, 0, remaining)
}

region_can_fit :: proc(shapes: []Shape, region: Region) -> bool {
	if region.width <= 0 || region.height <= 0 || len(region.counts) != len(shapes) do return false
	for count in region.counts do if count < 0 do return false
	region_cells := i64(region.width) * i64(region.height)
	if !area_fits(region_cells, required_area(shapes, region)) do return false
	if region_cells <= 64 do return region_can_fit_bits(shapes, region)

	cells := int(region_cells)
	occupied := make([]bool, cells)
	defer delete(occupied)
	remaining := make([]int, len(region.counts))
	defer delete(remaining)
	for i in 0..<len(remaining) do remaining[i] = region.counts[i]
	return pack_search(shapes, region, occupied, remaining)
}

solve_part1 :: proc(p: ^Puzzle) -> int {
	result := 0
	for region in p.regions {
		if region_can_fit(p.shapes, region) do result += 1
	}
	return result
}
