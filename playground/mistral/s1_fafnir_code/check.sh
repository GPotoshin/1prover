#!/bin/sh
# Runs the false conjectures against odin-prover's own source.
# Every clause in false_clauses.odin-prover is FALSE about the actual code.
# If any is PROVED, that is a soundness bug — report immediately.
#
# Usage from project root:
#   sh playground/mistral/s1_fafnir_code/check.sh [binary]

set -u
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT" || exit 1

BINARY=${1:-./odin-prover}
[ -x "$BINARY" ] || { echo "No binary at $BINARY"; exit 1; }

echo "=== False conjectures about odin-prover's own code ==="
echo "Binary: $BINARY"
echo ""

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

HOME="$tmp" "$BINARY" playground/mistral/s1_fafnir_code/false_clauses.odin-prover -no-cache -all > "$tmp/output" 2>&1
rc=$?

cat "$tmp/output"

echo ""
echo "=== Exit code: $rc ==="

# Count results — match lines that START with a procedure name followed by "proved"
# (not "not proved", not "aren't proved")
proved=$(grep -E '^  [a-z_]+ +proved ' "$tmp/output" | grep -v 'not proved\|aren.t proved\|wrong\|not verified' | wc -l | tr -d ' ')
wrong=$(grep -E '^  [a-z_]+ +wrong ' "$tmp/output" | wc -l | tr -d ' ')
not_proved=$(grep -E '^  [a-z_]+ +not proved ' "$tmp/output" | wc -l | tr -d ' ')
not_verified=$(grep -E '^  [a-z_]+ +not verified ' "$tmp/output" | wc -l | tr -d ' ')

echo "Proved: $proved (should be 0 — any proof is a bug)"
echo "Wrong (counterexample found): $wrong"
echo "Not proved: $not_proved"
echo "Not verified (unsupported): $not_verified"

if [ "$proved" -gt 0 ]; then
	echo ""
	echo "!!! SOUNDNESS BUG: $proved false clause(s) were PROVED !!!"
	grep -E '^  [a-z_]+ +proved ' "$tmp/output" | grep -v 'not proved\|aren.t proved'
	exit 1
fi

echo ""
echo "OK: no false clause was proved."
