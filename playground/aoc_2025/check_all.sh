#!/bin/sh
# Run every AoC 2025 package's executable tests and both fafnir modes.
# Each prover run is also kept next to the package as fafnir.txt and
# fafnir-strict.txt, so the logs cannot drift from the code they describe.
set -eu
cd "$(dirname "$0")/../.."

for d in playground/aoc_2025/day*; do
	[ -d "$d" ] || continue
	out="$d/.aoc_check"
	printf '\n=== %s: executable tests ===\n' "$d"
	odin run "$d" -out:"$out" -thread-count:1
	rm -f "$out"

	printf '%s\n' "=== $d: fafnir ==="
	if ./odin-prover "$d" -no-cache -all -jobs:1 >"$d/fafnir.txt" 2>&1; then
		cat "$d/fafnir.txt"
	else
		cat "$d/fafnir.txt"
		exit 1
	fi

	printf '%s\n' "=== $d: fafnir strict ==="
	if ./odin-prover "$d" -no-cache -all -jobs:1 -without:examples,lemmas >"$d/fafnir-strict.txt" 2>&1; then
		cat "$d/fafnir-strict.txt"
	else
		cat "$d/fafnir-strict.txt"
		exit 1
	fi
done
