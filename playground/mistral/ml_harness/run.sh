#!/bin/sh
# ML evaluation harness: compares three scheduling policies on held-out families.
# Revised per Astra's C-036/C-037/C-038/C-039.
#
# Policies:
#   fallback    — ./odin-prover -untrained: no learned table, no network.
#   table_only  — private build with TRUST :: 0: learned table, network ignored.
#   table_model — ./odin-prover (default, TRUST :: 1): learned table + network.
#
# The installed ./odin-prover (Astra's tested release) is used for fallback and
# table_model. Only table_only needs a private build from a /tmp copy.
#
# Usage from the project root:
#   sh playground/mistral/ml_harness/run.sh
#
# Results: playground/mistral/ml_harness/results/<policy>/<family>.txt
# Comparison: results/comparison.txt

set -u
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
HARNESS="$ROOT/playground/mistral/ml_harness"
RESULTS="$HARNESS/results"
FAMILIES="$HARNESS/families.txt"
mkdir -p "$RESULTS"

cd "$ROOT" || exit 1

# ── Use the installed binary for fallback and table_model ───────────────────
MAIN_BIN="$ROOT/odin-prover"
[ -x "$MAIN_BIN" ] || { echo "No ./odin-prover — ask Astra to install the release"; exit 1; }
echo "Using installed binary: $MAIN_BIN"

# ── Build table_only (TRUST=0) from a private copy ──────────────────────────
TABLE_ONLY_BIN=/tmp/odin-prover-ml-table-only
if [ ! -x "$TABLE_ONLY_BIN" ]; then
	echo "Building table_only (TRUST=0)..."
	COPY=/tmp/fafnir-trust0-$$
	rm -rf "$COPY"; mkdir -p "$COPY"
	cp *.odin "$COPY/" 2>/dev/null
	cp -r learning "$COPY/" 2>/dev/null
	cp -r running "$COPY/" 2>/dev/null
	cp -r z3 "$COPY/" 2>/dev/null
	cp built_in.odin-prover "$COPY/" 2>/dev/null
	sed -i '' 's/^TRUST :: 1 /TRUST :: 0 /' "$COPY/choices.odin"
	grep -q 'TRUST :: 0' "$COPY/choices.odin" || { echo "FAIL: TRUST not set"; rm -rf "$COPY"; exit 1; }
	(cd "$COPY" && odin build . -out:"$TABLE_ONLY_BIN" -extra-linker-flags:"-lc++" -debug 2>&1 | grep -vE 'Warning|Suggestion|address|call to|\^|~' || true)
	codesign -s - -f "$TABLE_ONLY_BIN" 2>/dev/null
	rm -rf "$COPY"
fi
[ -x "$TABLE_ONLY_BIN" ] || { echo "FAIL: table_only build"; exit 1; }
echo "Table-only binary: $TABLE_ONLY_BIN"

# ── Read the frozen family list ─────────────────────────────────────────────
families=$(grep -v '^#' "$FAMILIES" | grep -v '^$' | tr '\n' ' ')
[ -n "$families" ] || { echo "No families in $FAMILIES"; exit 1; }

# ── Run one family under one policy ─────────────────────────────────────────
run_one() {
	policy=$1; bin=$2; flags=$3; folder=$4
	name=$(basename "$folder")
	dir="$RESULTS/$policy"
	mkdir -p "$dir"
	out="$dir/$name.txt"
	tmp=$(mktemp -d)
	start=$(date +%s)
	HOME="$tmp" sh playground/opus_codex/quiet.sh "ml-$policy-$name" \
		perl -e '$p = fork; if (!$p) { setpgrp(0, 0); exec @ARGV } $SIG{ALRM} = sub { print "TIMEOUT\n"; kill "KILL", -$p; exit 124 }; alarm 120; waitpid $p, 0; exit($? >> 8)' \
		"$bin" "$folder" -all -no-cache -jobs:2 $flags \
		> "$out" 2>&1
	rc=$?
	end=$(date +%s)
	wall=$((end - start))
	rm -rf "$tmp"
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
	run_one fallback    "$MAIN_BIN"       "-untrained" "$folder"
	run_one table_only  "$TABLE_ONLY_BIN" ""          "$folder"
	run_one table_model "$MAIN_BIN"       ""          "$folder"
done

# ── Compare ─────────────────────────────────────────────────────────────────
echo ""
echo "=== Comparison ==="
compare="$RESULTS/comparison.txt"
: > "$compare"

for folder in $families; do
	[ -d "$folder" ] || continue
	name=$(basename "$folder")
	echo "" >> "$compare"
	echo "── $name ──" >> "$compare"

	for policy in fallback table_only table_model; do
		f="$RESULTS/$policy/$name.txt"
		[ -f "$f" ] && grep -E '^  [^ ]+ +proved' "$f" | awk '{print $1}' | sort > "$RESULTS/$policy/$name.proved"
	done

	gained=$(comm -13 "$RESULTS/fallback/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	lost=$(comm -23 "$RESULTS/fallback/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	[ -n "$gained" ] && echo "  model gained vs fallback:  $gained" >> "$compare"
	[ -n "$lost" ]   && echo "  model LOST vs fallback:    $lost" >> "$compare"

	gained_nn=$(comm -13 "$RESULTS/table_only/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	lost_nn=$(comm -23 "$RESULTS/table_only/$name.proved" "$RESULTS/table_model/$name.proved" 2>/dev/null | tr '\n' ' ')
	[ -n "$gained_nn" ] && echo "  network gained vs table:  $gained_nn" >> "$compare"
	[ -n "$lost_nn" ]   && echo "  network LOST vs table:    $lost_nn" >> "$compare"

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
