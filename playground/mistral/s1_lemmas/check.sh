#!/bin/sh
# S1 as it stands after O-015: the float proofs carry their assumption, the enum
# proofs rest on a written-down model, and every witness in replay.odin breaks.
binary=${ODIN_PROVER:-./odin-prover}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
[ -x "$binary" ] || { echo "there is no $binary"; exit 2; }
failed=0
report() { if [ -n "$2" ]; then echo "FAIL $1: $2"; failed=1; else echo "ok   $1"; fi; }

"$binary" playground/mistral/s1_lemmas -all -no-cache -jobs:2 >"$tmp/log" 2>&1
report "30 wrong" "$(grep -q '30 wrong' "$tmp/log" || echo "$(grep 'procedures and lemmas' "$tmp/log")")"
report "one without an example" "$(grep -q 'NOT PROVED in divide_by_itself_wrong' "$tmp/log" || echo 'divide_by_itself is not the one')"
report "nine proved" "$(grep -q '9 proved' "$tmp/log" || echo 'the count changed')"
report "seven float proofs carry the NaN note" "$([ "$(grep -c 'proved.*if no float is NaN or infinite' "$tmp/log")" = 7 ] || echo "got $(grep -c 'proved.*if no float is NaN or infinite' "$tmp/log")")"

odin run playground/mistral/s1_lemmas -out:"$tmp/replay" -thread-count:2 >"$tmp/replay.out" 2>&1
report "every witness breaks its lemma" "$([ "$(grep -c BREAKS "$tmp/replay.out")" = 40 ] || echo "$(grep -c BREAKS "$tmp/replay.out") of 40")"
report "no witness holds" "$(grep -q HOLDS "$tmp/replay.out" && echo 'a witness holds' || true)"

[ $failed -eq 0 ] && echo "all of S1 holds"
exit $failed
