package main

// For each distinct ID, count its occurrences and keep the three greatest
// frequencies. Ties keep the first ID seen.
most_common_product :: proc(ids: []int) -> int {
	values: [3]int
	counts: [3]int
	for i in 0..<len(ids) {
		first := true
		for j in 0..<i do if ids[j] == ids[i] { first = false; break }
		if !first do continue
		count := 0
		for id in ids do if id == ids[i] do count += 1
		for rank in 0..<3 {
			if count > counts[rank] {
				for k := 2; k > rank; k -= 1 { counts[k], values[k] = counts[k-1], values[k-1] }
				counts[rank], values[rank] = count, ids[i]
				break
			}
		}
	}
	return values[0] * values[1] * values[2]
}

// The six waypoint colors are encoded as 0 through 5, with red at 0.
waypoint_distance :: proc(program: []int) -> int {
	position, total := 0, 0
	for i in 0..<len(program) {
		color := program[i]
		distance := (color - position + 6) % 6
		if distance == 0 do distance = 6
		total += distance
		position = color
	}
	return total
}

// A row-major map. A square is counted once by its top-left corner and side.
count_squares :: proc(cells: []bool, width, height: int) -> int {
	total := 0
	for side in 1..<min(width, height) {
		for y in 0..<height-side {
			for x in 0..<width-side {
				top_left := y * width + x
				top_right := top_left + side
				bottom_left := top_left + side * width
				bottom_right := bottom_left + side
				if cells[top_left] && cells[top_right] && cells[bottom_left] && cells[bottom_right] do total += 1
			}
		}
	}
	return total
}

// '?' is encoded as -1; otherwise each cell is a color ID. The shortest
// repeating instruction sequence is the first compatible period.
minimum_barcode_period :: proc(barcode: []int) -> int {
	for period in 1..=len(barcode) {
		compatible := true
		for i in period..<len(barcode) {
			if barcode[i] >= 0 && barcode[i-period] >= 0 && barcode[i] != barcode[i-period] {
				compatible = false
				break
			}
		}
		if compatible do return period
	}
	return len(barcode)
}

// One accumulator instruction. op=0 means acc+x; op=1 means x-acc.
accumulator_step :: proc(acc, x, op, condition, threshold: int) -> int {
	if condition == 1 && !(acc < threshold) do return acc
	if condition == 2 && !(acc > threshold) do return acc
	return acc + x if op == 0 else x - acc
}

microwave_step :: proc(value, op, a, b: int) -> int {
	switch op {
	case 0: // append a as decimal digits
		place := 10
		for rest := a; rest >= 10; rest /= 10 do place *= 10
		return a if value == 0 else value * place + a
	case 1: return value * a
	case 2: return value / a if a > 0 else value
	case 3: // replace decimal digit a with b
		if value == 0 do return b if a == 0 else 0
		out, place, rest := 0, 1, value
		for rest > 0 {
			digit := rest % 10
			if digit == a do digit = b
			out += digit * place
			place *= 10
			rest /= 10
		}
		return out
	case 4: // decimal integer formed by the octal digits
		out, place, rest := 0, 1, value
		for rest > 0 {
			out += (rest % 8) * place
			place *= 10
			rest /= 8
		}
		return out
	case 5: return value / 10
	}
	return value
}

contains_int :: proc(values: []int, value: int) -> bool {
	for item in values do if item == value do return true
	return false
}

microwave_reachable_sum :: proc(ops, a, b: []int) -> int {
	seen: [dynamic]int
	frontier := make([]int, 1)
	append(&seen, 0)
	frontier[0] = 0
	for _ in 0..<3 {
		next: [dynamic]int
		for value in frontier {
			for button in 0..<len(ops) {
				candidate := microwave_step(value, ops[button], a[button], b[button])
				if !contains_int(seen[:], candidate) {
					append(&seen, candidate)
					append(&next, candidate)
				}
			}
		}
		frontier = make([]int, len(next))
		copy(frontier, next[:])
	}
	total := 0
	for value in seen do total += value
	return total
}

// Flattened undirected adjacency matrix. Returns the vertex with minimum
// maximum shortest-path distance; ties keep the smallest index.
graph_center :: proc(edges: []bool, n: int) -> int {
	dist: [dynamic]int
	for i in 0..<n*n do append(&dist, 1_000_000_000)
	for i in 0..<n {
		dist[i*n+i] = 0
		for j in 0..<n do if edges[i*n+j] do dist[i*n+j] = 1
	}
	for k in 0..<n do for i in 0..<n do for j in 0..<n {
		through := dist[i*n+k] + dist[k*n+j]
		if through < dist[i*n+j] do dist[i*n+j] = through
	}
	best, best_eccentricity := 0, 1_000_000_000
	for i in 0..<n {
		eccentricity := 0
		for j in 0..<n do eccentricity = max(eccentricity, dist[i*n+j])
		if eccentricity < best_eccentricity { best, best_eccentricity = i, eccentricity }
	}
	return best
}

resolve_target_coordinate :: proc(target: int, kind, left, right, dx, dy: []int) -> [2]int {
	n := len(kind)
	x, y: [dynamic]int
	known: [dynamic]bool
	for _ in 0..<n { append(&x, 0); append(&y, 0); append(&known, false) }
	for _ in 0..<n {
		changed := false
		for i in 0..<n {
			if known[i] do continue
			if kind[i] == 0 {
				x[i], y[i], known[i], changed = dx[i], dy[i], true, true
			} else if kind[i] == 1 && known[left[i]] {
				x[i], y[i], known[i], changed = x[left[i]] + dx[i], y[left[i]] + dy[i], true, true
			} else if kind[i] == 2 && known[left[i]] && known[right[i]] {
				x[i], y[i], known[i], changed = (x[left[i]] + x[right[i]]) / 2, (y[left[i]] + y[right[i]]) / 2, true, true
			}
		}
		if !changed do break
	}
	return [2]int{x[target], y[target]}
}

expand_password :: proc(seed: []u8, start, length: int) -> []u8 {
	if len(seed) == 0 || start < 0 || length < 0 do return make([]u8, 0)
	if start > max(int)-length do return make([]u8, 0)
	if length == 0 do return make([]u8, 0)
	end := start + length
	text: [dynamic]u8
	append(&text, ..seed)
	step := 1
	for len(text) < end {
		from := step - 1
		if from + step > len(text) do return make([]u8, 0)
		for offset := step - 1; offset >= 0; offset -= 1 do append(&text, text[from+offset])
		step += 1
	}
	password := make([]u8, length)
	copy(password, text[start:start+length])
	return password
}

run_accumulator :: proc(initial: int, ops, values, conditions, thresholds: []int) -> int {
	acc := initial
	for i in 0..<len(ops) do acc = accumulator_step(acc, values[i], ops[i], conditions[i], thresholds[i])
	return acc
}

// Trace directions use N=1, E=2, S=4, W=8.
trace_shape_mask :: proc(tile: u8) -> int {
	switch tile {
	case '|': return 5
	case '-': return 10
	case 'F': return 6
	case '7': return 12
	case 'L': return 3
	case 'J': return 9
	}
	return 0
}

trace_cost :: proc(tile: u8) -> int {
	switch tile {
	case '|': return 2
	case '-': return 3
	case 'F': return 5
	case '7': return 7
	case 'L': return 11
	case 'J': return 13
	}
	return 0
}

repair_trace_cost :: proc(board: []u8, width, height: int) -> int {
	shapes := [6]int{5, 10, 6, 12, 3, 9}
	chars := [6]u8{'|', '-', 'F', '7', 'L', 'J'}
	dirs := [4]int{1, 2, 4, 8}
	dx := [4]int{0, 1, 0, -1}
	dy := [4]int{-1, 0, 1, 0}
	opposite := [4]int{2, 3, 0, 1}
	changed := true
	for changed {
		changed = false
		for y in 0..<height do for x in 0..<width {
			index := y * width + x
			if board[index] != '.' do continue
			valid_count, chosen := 0, 0
			for shape_i in 0..<6 {
				mask, valid := shapes[shape_i], true
				for d in 0..<4 {
					nx, ny := x + dx[d], y + dy[d]
					if nx < 0 || nx >= width || ny < 0 || ny >= height {
						if mask & dirs[d] != 0 do valid = false
					} else {
						neighbor := board[ny*width+nx]
						if neighbor == '#' && mask & dirs[d] != 0 do valid = false
						if known_mask := trace_shape_mask(neighbor); known_mask != 0 {
							must_connect := known_mask & dirs[opposite[d]] != 0
							if must_connect != (mask & dirs[d] != 0) do valid = false
						}
					}
				}
				if valid { valid_count += 1; chosen = shape_i }
			}
			if valid_count == 1 { board[index] = chars[chosen]; changed = true }
		}
	}
	total := 0
	for y in 0..<height do for x in 0..<width {
		tile := board[y*width+x]
		if cost := trace_cost(tile); cost > 0 do total += cost * (1 + y + 1000*x)
	}
	return total
}

assignment_min_cost :: proc(costs: []int, n: int) -> int {
	states := 1 << uint(n)
	dp: [dynamic]int
	for _ in 0..<states do append(&dp, 1_000_000_000)
	dp[0] = 0
	for mask in 0..<states {
		row := 0
		for bit in 0..<n do if mask & (1 << uint(bit)) != 0 do row += 1
		if row >= n || dp[mask] >= 1_000_000_000 do continue
		for col in 0..<n {
			if mask & (1 << uint(col)) == 0 {
				next := mask | (1 << uint(col))
				dp[next] = min(dp[next], dp[mask] + costs[row*n+col])
			}
		}
	}
	return dp[states-1]
}

shortest_grid_crossing :: proc(open: []bool, width, height: int) -> int {
	dist: [dynamic]int
	queue: [dynamic]int
	dx := [4]int{-1, 1, 0, 0}
	dy := [4]int{0, 0, -1, 1}
	for _ in 0..<width*height do append(&dist, -1)
	for y in 0..<height {
		start := y * width
		if open[start] { dist[start] = 0; append(&queue, start) }
	}
	head := 0
	for head < len(queue) {
		at := queue[head]
		head += 1
		x, y := at % width, at / width
		if x == width-1 do return dist[at]
		for direction in 0..<4 {
			nx, ny := x + dx[direction], y + dy[direction]
			if nx >= 0 && nx < width && ny >= 0 && ny < height {
				next := ny * width + nx
				if open[next] && dist[next] < 0 { dist[next] = dist[at] + 1; append(&queue, next) }
			}
		}
	}
	return -1
}

// For each room type, recursive maps and mundane maps are stored as 25 bytes
// at offsets type_id*25. Port order is north, east, south, west.
day12_expanded_crossing :: proc(recursive_maps, floor_maps: []u8, root, expansions: int) -> int {
	if len(recursive_maps) != 256*25 || len(floor_maps) != 256*25 || root < 0 || root >= 256 || expansions < 0 || expansions > 8 do return -1
	inf := 1_000_000_000
	port_cells := [4]int{2, 14, 22, 10}
	dx := [4]int{-1, 1, 0, 0}
	dy := [4]int{0, 0, -1, 1}
	distances := make([]int, 256*16)
	defined: [256]bool
	defined[root] = true
	for t in 0..<256 do for cell in 0..<25 {
		if recursive_maps[t*25+cell] != 0 || floor_maps[t*25+cell] != 0 do defined[t] = true
	}
	for t in 0..<256 {
		if !defined[t] do continue
		for i in 0..<16 do distances[t*16+i] = inf
		for source_port in 0..<4 {
			local_dist := [25]int{}
			queue: [dynamic]int
			for i in 0..<25 do local_dist[i] = -1
			start := port_cells[source_port]
			if floor_maps[t*25+start] != '.' do continue
			local_dist[start] = 0
			append(&queue, start)
			head := 0
			for head < len(queue) {
				at := queue[head]
				head += 1
				x, y := at % 5, at / 5
				for d in 0..<4 {
					nx, ny := x + dx[d], y + dy[d]
					if nx >= 0 && nx < 5 && ny >= 0 && ny < 5 {
						next := ny*5 + nx
						if floor_maps[t*25+next] == '.' && local_dist[next] < 0 {
							local_dist[next] = local_dist[at] + 1
							append(&queue, next)
						}
					}
				}
			}
			for target_port in 0..<4 {
				steps := local_dist[port_cells[target_port]]
				distances[t*16+source_port*4+target_port] = inf if steps < 0 else steps
			}
		}
	}
	for _ in 0..<expansions {
		next_distances := make([]int, 256*16)
		for i in 0..<len(next_distances) do next_distances[i] = inf
		for t in 0..<256 {
			if !defined[t] do continue
			network := [10000]int{}
			for i in 0..<10000 do network[i] = inf
			for cell in 0..<25 {
				child := int(recursive_maps[t*25+cell])
				for p in 0..<4 do for q in 0..<4 {
					node_p, node_q := cell*4+p, cell*4+q
					steps := distances[child*16+p*4+q]
					if steps < network[node_p*100+node_q] do network[node_p*100+node_q] = steps
				}
			}
			for cell in 0..<25 {
				x, y := cell%5, cell/5
				if x < 4 {
					left_e, right_w := cell*4+1, (cell+1)*4+3
					network[left_e*100+right_w], network[right_w*100+left_e] = 1, 1
				}
				if y < 4 {
					upper_s, lower_n := cell*4+2, (cell+5)*4
					network[upper_s*100+lower_n], network[lower_n*100+upper_s] = 1, 1
				}
			}
			for k in 0..<100 do for i in 0..<100 {
				first := network[i*100+k]
				if first >= inf do continue
				for j in 0..<100 {
					second := network[k*100+j]
					if second < inf && first + second < network[i*100+j] do network[i*100+j] = first + second
				}
			}
			for p in 0..<4 do for q in 0..<4 {
				node_p := port_cells[p]*4 + p
				node_q := port_cells[q]*4 + q
				next_distances[t*16+p*4+q] = network[node_p*100+node_q]
			}
		}
		copy(distances, next_distances)
	}
	answer := distances[root*16+3*4+1]
	return -1 if answer >= inf else answer
}
