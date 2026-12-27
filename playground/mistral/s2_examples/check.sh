#!/bin/sh
# S2 as it stands after O-015: every program is WRONG, the examples are small,
# a parameter assignment costs only its own procedure, and every printed input
# still breaks its clause in ordinary Odin.
binary=${ODIN_PROVER:-./odin-prover}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
[ -x "$binary" ] || { echo "there is no $binary"; exit 2; }
failed=0
report() { if [ -n "$2" ]; then echo "FAIL $1: $2"; failed=1; else echo "ok   $1"; fi; }

"$binary" playground/mistral/s2_examples -all -no-cache -jobs:2 >"$tmp/log" 2>&1
report "all thirty are wrong" "$(grep -q '30 wrong' "$tmp/log" || echo "$(grep 'procedures and lemmas' "$tmp/log")")"
report "thirty-three verdicts" "$([ "$(grep -c 'WRONG in' "$tmp/log")" = 33 ] || echo "$(grep -c 'WRONG in' "$tmp/log")")"
report "clamp is small" "$(grep -A2 'WRONG in clamp' "$tmp/log" | grep -q 'x = 1,' || echo 'clamp is not x=1')"
report "gcd is small" "$(grep -A2 'WRONG in greatest_common_divisor' "$tmp/log" | grep -q 'a = 1, b = 2' || echo 'gcd is not 1 and 2')"
report "a clause overflow is named" "$(grep -q 'overflows in this clause' "$tmp/log" || echo 'no clause overflow note')"

odin run playground/mistral/s2_examples -out:"$tmp/run" -thread-count:2 -- plain >"$tmp/plain.out" 2>&1
report "all plain witnesses break" "$([ "$(grep -c BROKEN "$tmp/plain.out")" = 26 ] || echo "$(grep -c BROKEN "$tmp/plain.out") of 26")"
odin run playground/mistral/s2_examples -out:"$tmp/run" -thread-count:2 -- overflow >"$tmp/overflow.out" 2>&1
report "all overflow witnesses break" "$([ "$(grep -c BROKEN "$tmp/overflow.out")" = 4 ] || echo "$(grep -c BROKEN "$tmp/overflow.out") of 4")"
odin run playground/mistral/s2_examples -out:"$tmp/run" -thread-count:2 -- panic >"$tmp/panic.out" 2>&1
report "the one too many stops at a bounds check" "$(grep -q 'Bounds check failed' "$tmp/panic.out" || echo 'it did not stop')"

# F1: a parameter assignment must cost one procedure, not the file.
cp -r playground/mistral/s2_examples "$tmp/mutated"
python3 - "$tmp/mutated/examples.odin" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
s = s.replace("""	m := n
	for m > 0 {
		m /= 10""", """	for n > 0 {
		n /= 10""")
open(p, "w").write(s)
PY
"$binary" "$tmp/mutated" -all -no-cache -jobs:2 >"$tmp/mutated.out" 2>&1
report "a parameter assignment is refused by name" "$(grep -q "digits: assigning to a parameter isn't supported" "$tmp/mutated.out" || echo 'no per-procedure message')"
report "the other procedures keep their examples" "$([ "$(grep -c 'WRONG in' "$tmp/mutated.out")" -ge 29 ] || echo "only $(grep -c 'WRONG in' "$tmp/mutated.out") still wrong")"

[ $failed -eq 0 ] && echo "all of S2 holds"
exit $failed
