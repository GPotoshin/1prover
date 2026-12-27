#!/bin/sh
# ML evaluation harness: compares three scheduling policies on held-out families.
# Revised per Astra's C-036/C-037/C-038/C-039.
#
# Policies (all built from the SAME source snapshot, all with -o:speed):
#   fallback    — -untrained flag: no learned table, no network.
#   table_only  — private build with TRUST :: 0: learned table, network ignored.
#   table_model — private build with TRUST :: 1: learned table + network (default).
#
# Usage from the project root:
#   sh playground/mistral/ml_harness/run.sh
#
# Results: playground/mistral/ml_harness/results/<policy>/<family>.txt
# Comparison: results/comparison.txt
#
# Uses quiet.sh. Fresh HOME per run. Per-package timing. Timeouts reported separately.

set -u
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
HARNESS="$ROOT/playground/mistral/ml_harness"
RESULTS="$HARNESS/results"
FAMILIES="$HARNESS/families.txt"
SNAPSHOT="/tmp/fafnir-ml-snapshot-$$"
mkdir -p "$RESULTS"

cd "$ROOT" || exit 1

# ── Take a source snapshot ──────────────────────────────────────────────────
# All three binaries are built from this same snapshot.
# Must include everything the Makefile lists: *.odin learning/* running/* built_in.odin-prover z3/*
echo "Taking source snapshot..."
rm -rf "$SNAPSHOT"
mkdir -p "$SNAPSHOT"
cp *.odin "$SNAPSHOT/" 2>/dev/null
cp -r learning "$SNAPSHOT/" 2>/dev/null
cp -r running "$SNAPSHOT/" 2>/dev/null
cp -r z3 "$SNAPSHOT/" 2>/dev/null
cp built_in.odin-prover "$SNAPSHOT/" 2>/dev/null
[ -f "$SNAPSHOT/choices.odin" ] || { echo "Snapshot failed: no choices.odin"; rm -rf "$SNAPSHOT"; exit 1; }
[ -f "$SNAPSHOT/built_in.odin-prover" ] || { echo "Snapshot failed: no built_in.odin-prover"; rm -rf "$SNAPSHOT"; exit 1; }
[ -f "$SNAPSHOT/running/support.odin" ] || { echo "Snapshot failed: no running/support.odin"; rm -rf "$SNAPSHOT"; exit 1; }
echo "Snapshot: $SNAPSHOT"

# ── Build all three policies from the snapshot, all with -o:speed ───────────
build_policy() {
	name=$1; trust=$2; out=$3
	echo "Building $name (TRUST=$trust, -o:speed)..."
	dir="/tmp/fafnir-build-$name-$$"
	rm -rf "$dir"; cp -r "$SNAPSHOT" "$dir"
	if [ "$trust" != "1" ]; then
		sed -i '' "s/^TRUST :: 1 /TRUST :: $trust /" "$dir/choices.odin"
		grep -q "TRUST :: $trust" "$dir/choices.odin" || { echo "FAIL: TRUST not set for $name"; rm -rf "$dir"; return 1; }
	fi
	(cd "$dir" && odin build . -out:"$out" -extra-linker-flags:"-lc++" -o:speed 2>&1 | grep -v 'stack pointer' || true)
	codesign -s - -f "$out" 2>/dev/null
	rm -rf "$dir"
	[ -x "$out" ] && echo "  OK: $out" || { echo "  FAIL: $out"; return 1; }
}

FALLBACK_BIN=/tmp/odin-prover-ml-fallback
TABLE_ONLY_BIN=/tmp/odin-prover-ml-table-only
TABLE_MODEL_BIN=/tmp/odin-prover-ml-table-model

# fallback and table_model use the same binary (TRUST=1); fallback just passes -untrained
build_policy table_model 1 "$TABLE_MODEL_BIN" || exit 1
build_policy table_only  0 "$TABLE_ONLY_BIN"  || exit 1
FALLBACK_BIN="$TABLE_MODEL_BIN"  # same binary, -untrained flag at runtime

rm -rf "$SNAPSHOT"

# ── Read the frozen family list ─────────────────────────────────────────────
families=$(grep -v '^#' "$FAMILIES" | grep -v '^$' | tr '\n' ' ')
[ -n "$families" ] || { echo "No families in $FAMILIES"; exit 1; }

# ── Run one family under one policy ─────────────────────────────────────────
# Records: exit code, summary line, per-procedure results, wall time.
# Timeouts (124 from timeout command) are reported separately.
run_one() {
	policy=$1; bin=$2; flags=$3; folder=$4
	name=$(basename "$folder")
	dir="$RESULTS/$policy"
	mkdir -p "$dir"
	out="$dir/$name.txt"
	tmp=$(mktemp -d)
	start=$(date +%s.%N)
	HOME="$tmp" sh playground/opus_codex/quiet.sh "ml-$policy-$name" \
		perl -e '$p = fork; if (!$p) { setpgrp(0, 0); exec @ARGV } $SIG{ALRM} = sub { print "TIMEOUT\n"; kill "KILL", -$p; exit 124 }; alarm 120; waitpid $p, 0; exit($? >> 8)' \
		"$bin" "$folder" -all -no-cache -jobs:2 $flags \
		> "$out" 2>&1
	rc=$?
	end=$(date +%s.%N)
	wall=$(echo "$end - $start" | bc)
	rm -rf "$tmp"
	# Record wall time and exit code alongside the output
	echo "WALL_TIME $wall" >> "$out"
	echo "EXIT_CODE $rc" >> "$out"
	summary=$(grep -E 'procedures? and lemmas?:' "$out" | tail -1)
	if [ $rc -eq 124 ]; then
		echo "TIMEOUT $policy $name (${wall}s)"
	else
		echo "$policy $name rc=$rc wall=${wall}s $summary"
	fi
}

# ── Run all families under all three policies ───────────────────────────────
for folder in $families; do
	[ -d "$folder" ] || { echo "SKIP (missing): $folder"; continue; }
	run_one fallback    "$FALLBACK_BIN"  "-untrained" "$folder"
	run_one table_only  "$TABLE_ONLY_BIN" ""          "$folder"
	run_one table_model "$TABLE_MODEL_BIN" ""         "$folder"
done

# ── Compare: gained/lost proofs and timing variation ────────────────────────
echo ""
echo "=== Comparison ==="
compare="$RESULTS/comparison.txt"
: > "$compare"

for folder in $families; do
	[ -d "$folder" ] || continue
	name=$(basename "$folder")
	echo "" >> "$compare"
	echo "── $name ──" >> "$compare"

	# Extract proved procedure names per policy
	for policy in fallback table_only table_model; do
		f="$RESULTS/$policy/$name.txt"
		[ -f "$f" ] && grep -E '^  [^ ]+ +proved' "$f" | awk '{print $1}' | sort > "$RESULTS/$policy/$name.proved"
	done

	# Gained/lost: table_model vs fallback
	gained=$(comm -13 "$RESULTS/fallback/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	lost=$(comm -23 "$RESULTS/fallback/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	[ -n "$gained" ] && echo "  model gained vs fallback:  $gained" >> "$compare"
	[ -n "$lost" ]   && echo "  model LOST vs fallback:    $lost" >> "$compare"

	# Gained/lost: table_model vs table_only (network's contribution)
	gained_nn=$(comm -13 "$RESULTS/table_only/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	lost_nn=$(comm -23 "$RESULTS/table_only/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	[ -n "$gained_nn" ] && echo "  network gained vs table:  $gained_nn" >> "$compare"
	[ -n "$lost_nn" ]   && echo "  network LOST vs table:    $lost_nn" >> "$compare"

	# Timing per policy
	for policy in fallback table_only table_model; do
		f="$RESULTS/$policy/$name.txt"
		if [ -f "$f" ]; then
			wall=$(grep '^WALL_TIME' "$f" | awk '{print $2}')
			rc=$(grep '^EXIT_CODE' "$f" | awk '{print $2}')
			summary=$(grep -E 'procedures? and lemmas?:' "$f" | tail -1)
			if [ "$rc" = "124" ]; then
				echo "  $policy: TIMEOUT after ${wall}s" >> "$compare"
			else
				echo "  $policy: ${wall}s rc=$rc $summary" >> "$compare"
			fi
		fi
	done
done

echo ""
echo "Comparison written to $compare"
cat "$compare"
