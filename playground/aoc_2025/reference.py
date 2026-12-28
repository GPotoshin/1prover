#!/usr/bin/env python3
"""Second implementation of the AoC 2025 samples, to cross-check the Odin run.

The Odin packages assert the published sample answers. This file derives the
same numbers from an independent implementation written straight from the puzzle
statements, so a wrong answer in the Odin code cannot agree with a copied
constant by accident. It only covers the samples: the official inputs need a
login and were not available.

    python3 playground/aoc_2025/reference.py

It takes about two minutes, nearly all of it in day 12: proving that the third
sample region cannot be packed means exhausting the search, which the Odin
bitboard version does far faster.
"""
import math
import re
from functools import lru_cache
from itertools import combinations


def day1(seq):
    pos, p1, p2 = 50, 0, 0
    for token in seq.split():
        step = -1 if token[0] == 'L' else 1
        for _ in range(int(token[1:])):
            pos = (pos + step) % 100
            p2 += pos == 0
        p1 += pos == 0
    return p1, p2


def day2(spec):
    def repeats(s, k):
        return len(s) % k == 0 and s == s[:k] * (len(s) // k)

    def bad1(s):
        return len(s) > 0 and len(s) % 2 == 0 and s[:len(s) // 2] == s[len(s) // 2:]

    def bad2(s):
        return any(repeats(s, k) for k in range(1, len(s)))

    p1 = p2 = 0
    for piece in spec.replace('\n', ' ').split(','):
        lo, hi = map(int, piece.strip().split('-'))
        for n in range(lo, hi + 1):
            s = str(n)
            p1 += n if bad1(s) else 0
            p2 += n if bad2(s) else 0
    return p1, p2


def day3(banks):
    def best_k(s, k):
        stack, drop = [], len(s) - k
        for ch in s:
            while stack and drop and stack[-1] < ch:
                stack.pop()
                drop -= 1
            stack.append(ch)
        return int(''.join(stack[:k]))

    p1 = sum(max(int(a + b) for a, b in combinations(bank, 2)) for bank in banks)
    return p1, sum(best_k(bank, 12) for bank in banks)


def day4(text):
    grid = [list(row) for row in text.strip('\n').split('\n')]
    rows, cols = len(grid), len(grid[0])

    def neighbors(r, c):
        return sum(1 for dr in (-1, 0, 1) for dc in (-1, 0, 1)
                   if (dr or dc) and 0 <= r + dr < rows and 0 <= c + dc < cols
                   and grid[r + dr][c + dc] == '@')

    def accessible(r, c):
        return grid[r][c] == '@' and neighbors(r, c) < 4

    p1 = sum(accessible(r, c) for r in range(rows) for c in range(cols))
    p2 = 0
    while True:
        wave = [(r, c) for r in range(rows) for c in range(cols) if accessible(r, c)]
        if not wave:
            return p1, p2
        for r, c in wave:
            grid[r][c] = '.'
        p2 += len(wave)


def day5(ranges, ids):
    spans = sorted(tuple(map(int, r.split('-'))) for r in ranges.split())
    p1 = sum(1 for i in ids.split() if any(lo <= int(i) <= hi for lo, hi in spans))
    merged = []
    for lo, hi in spans:
        if merged and lo <= merged[-1][1]:
            merged[-1][1] = max(merged[-1][1], hi)
        else:
            merged.append([lo, hi])
    return p1, sum(hi - lo + 1 for lo, hi in merged)


def day6(text):
    rows = text.split('\n')
    while rows and rows[-1] == '':
        rows.pop()
    width = max(len(r) for r in rows)
    rows = [r.ljust(width) for r in rows]
    numbers, ops = rows[:-1], rows[-1]

    columns = [r.split() for r in numbers]
    p1 = 0
    for c, op in enumerate(ops.split()):
        values = [int(columns[r][c]) for r in range(len(numbers))]
        p1 += sum(values) if op == '+' else math.prod(values)

    p2, start = 0, 0
    while start < width:
        if all(row[start] == ' ' for row in rows):
            start += 1
            continue
        end = start
        while end < width and not all(row[end] == ' ' for row in rows):
            end += 1
        op = [ch for ch in ops[start:end] if ch in '+*']
        assert len(op) == 1, (start, end, op)
        values = []
        for c in range(end - 1, start - 1, -1):
            digits = ''.join(numbers[r][c] for r in range(len(numbers))
                             if numbers[r][c] != ' ')
            if digits:
                values.append(int(digits))
        p2 += sum(values) if op[0] == '+' else math.prod(values)
        start = end
    return p1, p2


def day7(text):
    rows = [r for r in text.split('\n') if r]
    rows_n, cols = len(rows), len(rows[0])
    start_row = next(r for r in range(rows_n) if 'S' in rows[r])
    active = [False] * cols
    ways = [0] * cols
    active[rows[start_row].index('S')] = True
    ways[rows[start_row].index('S')] = 1
    splits = 0
    for r in range(start_row, rows_n):
        splits += sum(1 for c in range(cols) if active[c] and rows[r][c] == '^')
        next_active, next_ways = [False] * cols, [0] * cols
        for c in range(cols):
            if not active[c]:
                continue
            if rows[r][c] == '^':
                for d in (-1, 1):
                    if 0 <= c + d < cols:
                        next_active[c + d] = True
                        next_ways[c + d] += ways[c]
            else:
                next_active[c] = True
                next_ways[c] += ways[c]
        active, ways = next_active, next_ways
    return splits, sum(ways)


def day8(points, budget=None):
    n = len(points)
    pairs = sorted((sum((a - b) ** 2 for a, b in zip(points[i], points[j])), i, j)
                   for i, j in combinations(range(n), 2))
    parent, size = list(range(n)), [1] * n

    def find(x):
        while parent[x] != x:
            x = parent[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra == rb:
            return False
        if size[ra] < size[rb]:
            ra, rb = rb, ra
        parent[rb] = ra
        size[ra] += size[rb]
        return True

    p1 = None
    if budget is not None:
        for _, i, j in pairs[:budget]:
            union(i, j)
        sizes = sorted((size[i] for i in range(n) if parent[i] == i), reverse=True)
        p1 = sizes[0] * sizes[1] * sizes[2] if len(sizes) >= 3 else None
    remaining, p2 = n, None
    for _, i, j in pairs:
        if union(i, j):
            remaining -= 1
            if remaining == 1:
                p2 = points[i][0] * points[j][0]
                break
    return p1, p2


def day9(text):
    points = [tuple(map(int, m)) for m in re.findall(r'(\d+),(\d+)', text)]

    def area(a, b):
        return (abs(a[0] - b[0]) + 1) * (abs(a[1] - b[1]) + 1)

    p1 = max(area(a, b) for a, b in combinations(points, 2))
    edges = list(zip(points, points[1:] + points[:1]))
    edge_cells = set()
    for (x0, y0), (x1, y1) in edges:
        if x0 == x1:
            edge_cells.update((x0, y) for y in range(min(y0, y1), max(y0, y1) + 1))
        else:
            edge_cells.update((x, y0) for x in range(min(x0, x1), max(x0, x1) + 1))

    def inside(x, y):
        if (x, y) in edge_cells:
            return True
        crossings = sum(1 for (x0, y0), (x1, y1) in edges
                        if x0 == x1 and x0 > x and min(y0, y1) < y < max(y0, y1))
        return crossings % 2 == 1

    xs = [p[0] for p in points]
    ys = [p[1] for p in points]
    good = {(x, y): inside(x, y)
            for x in range(min(xs), max(xs) + 1) for y in range(min(ys), max(ys) + 1)}
    p2 = 0
    for a, b in combinations(points, 2):
        x0, x1 = sorted((a[0], b[0]))
        y0, y1 = sorted((a[1], b[1]))
        if all(good[(x, y)] for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)):
            p2 = max(p2, area(a, b))
    return p1, p2


def day10(text):
    def part1(lights, buttons):
        target = sum(1 << i for i, ch in enumerate(lights) if ch == '#')
        best = None
        for mask in range(1 << len(buttons)):
            value = 0
            for i, button in enumerate(buttons):
                if mask >> i & 1:
                    for c in button:
                        value ^= 1 << c
            if value == target:
                count = bin(mask).count('1')
                best = count if best is None else min(best, count)
        return best

    def part2(buttons, joltage):
        import heapq
        start = tuple(joltage)
        best = {start: 0}
        heap = [(0, start)]
        while heap:
            distance, state = heapq.heappop(heap)
            if distance > best.get(state, 1 << 60):
                continue
            if not any(state):
                return distance
            for button in buttons:
                nxt = list(state)
                for i in button:
                    nxt[i] -= 1
                if any(v < 0 for v in nxt):
                    continue
                nxt = tuple(nxt)
                if distance + 1 < best.get(nxt, 1 << 60):
                    best[nxt] = distance + 1
                    heapq.heappush(heap, (distance + 1, nxt))
        return None

    machines = []
    for line in text.strip().split('\n'):
        lights = re.match(r'\[([.#]+)\]', line.strip()).group(1)
        buttons = [[int(i) for i in b.split(',')]
                   for b in re.findall(r'\(([\d,]+)\)', line)]
        joltage = [int(x) for x in re.search(r'\{([\d,]+)\}', line).group(1).split(',')]
        machines.append((lights, buttons, joltage))
    return (sum(part1(l, b) for l, b, _ in machines),
            sum(part2(b, j) for _, b, j in machines))


def day11(text):
    graph = {}
    for line in text.strip().split('\n'):
        name, outputs = line.split(':')
        graph[name.strip()] = outputs.split()

    @lru_cache(None)
    def paths(node, target):
        if node == target:
            return 1
        return sum(paths(o, target) for o in graph.get(node, ()))

    p1 = paths('you', 'out')
    paths.cache_clear()
    dac_first = paths('svr', 'dac') * paths('dac', 'fft') * paths('fft', 'out')
    paths.cache_clear()
    fft_first = paths('svr', 'fft') * paths('fft', 'dac') * paths('dac', 'out')
    return p1, dac_first + fft_first


def day12(text):
    blocks = text.strip('\n').split('\n\n')
    *shapes, region_block = blocks
    cells = []
    for block in shapes:
        rows = block.split('\n')[1:]
        cells.append([(x, y) for y, row in enumerate(rows)
                      for x, ch in enumerate(row) if ch == '#'])

    regions = []
    for line in region_block.split('\n'):
        dims, counts = line.split(':')
        w, h = map(int, dims.split('x'))
        regions.append((w, h, [int(c) for c in counts.split()]))

    def orientations(shape):
        seen = set()
        for flip in (False, True):
            for rot in range(4):
                out = []
                for x, y in shape:
                    if flip:
                        x = -x
                    for _ in range(rot):
                        x, y = -y, x
                    out.append((x, y))
                mx = min(x for x, _ in out)
                my = min(y for _, y in out)
                seen.add(tuple(sorted((x - mx, y - my) for x, y in out)))
        return [list(o) for o in seen]

    def fits(w, h, counts):
        if sum(c * len(cells[i]) for i, c in enumerate(counts)) > w * h:
            return False
        occupied = [[False] * w for _ in range(h)]
        left = list(counts)
        shapes_oriented = [orientations(s) for s in cells]

        def free(blocks, ox, oy):
            return all(ox + x < w and oy + y < h and not occupied[oy + y][ox + x]
                       for x, y in blocks)

        def mark(blocks, ox, oy, value):
            for x, y in blocks:
                occupied[oy + y][ox + x] = value

        def search():
            if not any(left):
                return True
            if sum(left[i] * len(cells[i]) for i in range(len(cells))) > \
                    sum(1 for row in occupied for cell in row if not cell):
                return False
            best, fewest, choices = -1, 0, []
            for i in range(len(cells)):
                if left[i] == 0:
                    continue
                options = [(blocks, ox, oy) for blocks in shapes_oriented[i]
                           for oy in range(h) for ox in range(w) if free(blocks, ox, oy)]
                if not options:
                    return False
                if best < 0 or len(options) < fewest:
                    best, fewest, choices = i, len(options), options
            for blocks, ox, oy in choices:
                mark(blocks, ox, oy, True)
                left[best] -= 1
                if search():
                    return True
                left[best] += 1
                mark(blocks, ox, oy, False)
            return False

        return search()

    return sum(1 for w, h, c in regions if fits(w, h, c))


DAY1 = "L68 L30 R48 L5 R60 L55 L1 L99 R14 L82"
DAY2 = ("11-22,95-115,998-1012,1188511880-1188511890,222220-222224,"
        "1698522-1698528,446443-446449,38593856-38593862,565653-565659,"
        "824824821-824824827,2121212118-2121212124")
DAY3 = ["987654321111111", "811111111111119", "234234234234278",
        "818181911112111"]
DAY4 = """..@@.@@@@.
@@@.@.@.@@
@@@@@.@.@@
@.@@@@..@.
@@.@@@@.@@
.@@@@@@@.@
.@.@.@.@@@
@.@@@.@@@@
.@@@@@@@@.
@.@.@@@.@."""
DAY5_R = "3-5 10-14 16-20 12-18"
DAY5_I = "1 5 8 11 17 32"
DAY6 = """123 328  51 64 
 45 64  387 23 
  6 98  215 314
*   +   *   +  """
DAY7 = """.......S.......
...............
.......^.......
...............
......^.^......
...............
.....^.^.^.....
...............
....^.^...^....
...............
...^.^...^.^...
...............
..^...^.....^..
...............
.^.^.^.^.^...^.
..............."""
DAY8 = [(162, 817, 812), (57, 618, 57), (906, 360, 560), (592, 479, 940),
        (352, 342, 300), (466, 668, 158), (542, 29, 236), (431, 825, 988),
        (739, 650, 466), (52, 470, 668), (216, 146, 977), (819, 987, 18),
        (117, 168, 530), (805, 96, 715), (346, 949, 466), (970, 615, 88),
        (941, 993, 340), (862, 61, 35), (984, 92, 344), (425, 690, 689)]
DAY9 = """7,1
11,1
11,7
9,7
9,5
2,5
2,3
7,3"""
DAY10 = """[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}
[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}
[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}"""
DAY11_1 = """aaa: you hhh
you: bbb ccc
bbb: ddd eee
ccc: ddd eee fff
ddd: ggg
eee: out
fff: out
ggg: out
hhh: ccc fff iii
iii: out"""
DAY11_2 = """svr: aaa bbb
aaa: fft
fft: ccc
bbb: tty
tty: ccc
ccc: ddd eee
ddd: hub
hub: fff
eee: dac
dac: fff
fff: ggg hhh
ggg: out
hhh: out"""
DAY12 = "\n".join([
    "0:", "###", "##.", "##.", "",
    "1:", "###", "##.", ".##", "",
    "2:", ".##", "###", "##.", "",
    "3:", "##.", "###", "##.", "",
    "4:", "###", "#..", "###", "",
    "5:", "###", ".#.", "###", "",
    "4x4: 0 0 0 0 2 0",
    "12x5: 1 0 1 0 2 2",
    "12x5: 1 0 1 0 3 2",
])


def main():
    print("day01", *day1(DAY1))
    print("day02", *day2(DAY2))
    print("day03", *day3(DAY3))
    print("day04", *day4(DAY4))
    print("day05", *day5(DAY5_R, DAY5_I))
    print("day06", *day6(DAY6))
    print("day07", *day7(DAY7))
    print("day08", day8(DAY8, 10)[0], day8(DAY8)[1])
    print("day09", *day9(DAY9))
    print("day10", *day10(DAY10))
    print("day11", day11(DAY11_1)[0], day11(DAY11_2)[1])
    print("day12", day12(DAY12))


main()
