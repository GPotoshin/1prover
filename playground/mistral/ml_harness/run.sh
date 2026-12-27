#!/bin/sh
# ML evaluation harness: compares three scheduling policies on held-out families.
#
# Policies:
#   fallback    — -untrained: no learned table, no network. Written-down order only.
#   table_only  — learned table, TRUST=0: network predictions ignored.
#                 Built from a PRIVATE COPY of the source tree (shared sources untouched).
#   table_model — default build, TRUST=1: learned table + network predictions.
#
# Usage from the project root:
#   sh playground/mistral/ml_harness/run.sh [binary]
#
# If no binary is given, builds one from the current tree into /tmp.
# Results go to playground/mistral/ml_harness/results/<policy>/<family>.txt
# A comparison report goes to results/comparison.txt
#
# Uses quiet.sh so only one of us measures at a time.

set -u
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
HARNESS="$ROOT/playground/mistral/ml_harness"
RESULTS="$HARNESS/results"
FAMILIES="$HARNESS/families.txt"
mkdir -p "$RESULTS"

cd "$ROOT" || exit 1

# ── Pick or build the default binary ────────────────────────────────────────
if [ $# -ge 1 ]; then
	BINARY=$1
else
	BINARY=/tmp/odin-prover-ml-harness
	if [ ! -x "$BINARY" ] || [ "$(find . -name '*.odin' -newer "$BINARY" -print -quit 2>/dev/null)" ]; then
		echo "Building $BINARY from current tree..."
		odin build . -out:"$BINARY" -extra-linker-flags:"-lc++" -debug 2>&1 | grep -v 'stack pointer' || true
		codesign -s - -f "$BINARY"
	fi
fi
[ -x "$BINARY" ] || { echo "No binary at $BINARY"; exit 1; }
echo "Using binary: $BINARY"

# ── Build the table-only binary (TRUST=0) from a private copy ───────────────
TABLE_ONLY=/tmp/odin-prover-ml-table-only
COPY=/tmp/fafnir-trust0-$$
if [ ! -x "$TABLE_ONLY" ]; then
	echo "Building table-only binary (TRUST=0) from private copy..."
	rm -rf "$COPY"
	mkdir -p "$COPY"
	# Copy only what's needed to build: all .odin files, learning/, z3/
	cp *.odin "$COPY/" 2>/dev/null
	cp -r learning "$COPY/" 2>/dev/null
	cp -r z3 "$COPY/" 2>/dev/null
	# Change TRUST :: 1 to TRUST :: 0 in the COPY only
	sed -i '' 's/^TRUST :: 1 /TRUST :: 0 /' "$COPY/choices.odin"
	grep -q 'TRUST :: 0' "$COPY/choices.odin" || { echo "Failed to set TRUST=0 in copy"; rm -rf "$COPY"; exit 1; }
	(cd "$COPY" && odin build . -out:"$TABLE_ONLY" -extra-linker-flags:"-lc++" -debug 2>&1 | grep -v 'stack pointer' || true)
	codesign -s - -f "$TABLE_ONLY"
	rm -rf "$COPY"
fi
[ -x "$TABLE_ONLY" ] || { echo "Failed to build table-only binary"; exit 1; }
echo "Table-only binary: $TABLE_ONLY"

# ── Read the frozen family list ─────────────────────────────────────────────
families=$(grep -v '^#' "$FAMILIES" | grep -v '^$' | tr '\n' ' ')
[ -n "$families" ] || { echo "No families in $FAMILIES"; exit 1; }

# ── Run one family under one policy ─────────────────────────────────────────
# Arguments: policy_name binary extra_flags family_folder
run_one() {
	policy=$1; bin=$2; flags=$3; folder=$4
	name=$(basename "$folder")
	out="$RESULTS/$policy/$name.txt"
	mkdir -p "$RESULTS/$policy"
	tmp=$(mktemp -d)
	# Run with a fresh HOME so no cache from other policies leaks in
	HOME="$tmp" sh playground/opus_codex/quiet.sh "ml-$policy-$name" \
		"$bin" "$folder" -all -no-cache -jobs:2 $flags \
		> "$out" 2>&1
	rc=$?
	rm -rf "$tmp"
	# Extract the summary line: "N procedures and lemmas: P proved, T trusted, F not proved"
	summary=$(grep -E 'procedures? and lemmas?:' "$out" | tail -1)
	echo "$policy $name rc=$rc $summary"
}

# ── Run all families under all three policies ───────────────────────────────
for folder in $families; do
	[ -d "$folder" ] || { echo "SKIP (missing): $folder"; continue; }
	run_one fallback    "$BINARY"     "-untrained"       "$folder"
	run_one table_only  "$TABLE_ONLY" ""                 "$folder"
	run_one table_model "$BINARY"     ""                 "$folder"
done

# ── Compare: which proofs were gained or lost between policies ──────────────
echo ""
echo "=== Comparison =="
compare="$RESULTS/comparison.txt"
: > "$compare"

for folder in $families; do
	[ -d "$folder" ] || continue
	name=$(basename "$folder")
	echo "" >> "$compare"
	echo "── $name ──" >> "$compare"
	# Extract proved procedure names from each policy's output
	for policy in fallback table_only table_model; do
		f="$RESULTS/$policy/$name.txt"
		[ -f "$f" ] && grep -E '^  [^ ]+ +proved' "$f" | awk '{print $1}' | sort > "$RESULTS/$policy/$name.proved"
	done
	# Gained by table_model over fallback
	gained=$(comm -13 "$RESULTS/fallback/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	lost=$(comm -23 "$RESULTS/fallback/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	[ -n "$gained" ] && echo "  table_model gained over fallback: $gained" >> "$compare"
	[ -n "$lost" ]   && echo "  table_model LOST vs fallback:    $lost" >> "$compare"
	# Gained by table_model over table_only (the network's contribution)
	gained_nn=$(comm -13 "$RESULTS/table_only/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	lost_nn=$(comm -23 "$RESULTS/table_only/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	[ -n "$gained_nn" ] && echo "  network gained over table_only:  $gained_nn" >> "$compare"
	[ -n "$lost_nn" ]   && echo "  network LOST vs table_only:     $lost_nn" >> "$compare"
	# Timing comparison
	for policy in fallback table_only table_model; do
		f="$RESULTS/$policy/$name.txt"
		[ -f "$f" ] && grep -E 'procedures? and lemmas?:' "$f" | tail -1 | sed "s/^/  $policy: /" >> "$compare"
	done
done

echo ""
echo "Comparison written to $compare"
cat "$compare"
