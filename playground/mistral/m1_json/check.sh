#!/bin/sh
# What M1 promises: with -json, stdout is one JSON document and every other line is on stderr.
# Without -json nothing changes. ODIN_PROVER=path takes another binary than ./odin-prover.
binary=${ODIN_PROVER:-./odin-prover}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
[ -x "$binary" ] || { echo "there is no $binary"; exit 2; }
failed=0

is_json() { python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$1" 2>/dev/null; }

report() { # name, what is wrong
	if [ -n "$2" ]; then echo "FAIL $1: $2"; failed=1; else echo "ok   $1"; fi
}

# 1. A run that proves something.
"$binary" test/collections/bytes -json -no-cache -jobs:2 >"$tmp/one.out" 2>"$tmp/one.err"
report "proved run exits 0" "$([ $? -eq 0 ] || echo "exit $?")"
report "proved run writes JSON" "$(is_json "$tmp/one.out" || echo 'stdout is not JSON')"
report "proved run says proved" "$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));sys.exit(0 if d["proved"] else 1)' "$tmp/one.out" || echo 'proved is false')"
report "proved run keeps the human log on stderr" "$([ -s "$tmp/one.err" ] || echo 'stderr is empty, the log is lost')"

# 2. A run that fails.
"$binary" test/wrong/int_results.odin -json -no-cache -jobs:2 >"$tmp/two.out" 2>"$tmp/two.err"
report "failing run exits 1" "$([ $? -eq 1 ] || echo "exit $?")"
report "failing run writes JSON" "$(is_json "$tmp/two.out" || echo 'stdout is not JSON')"
report "failing run says not proved" "$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));sys.exit(0 if not d["proved"] and d["messages"] else 1)' "$tmp/two.out" || echo 'proved or messages are wrong')"
report "failing run puts the messages on stderr too" "$(grep -q 'NOT PROVED\|WRONG' "$tmp/two.err" || echo 'no verdict on stderr')"

# 3. A file that isn't there still gets an answer.
"$binary" no-such-file.odin -json >"$tmp/three.out" 2>"$tmp/three.err"
report "missing file exits 1" "$([ $? -eq 1 ] || echo "exit $?")"
report "missing file writes JSON" "$(is_json "$tmp/three.out" || echo 'stdout is not JSON')"
report "missing file says why" "$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));sys.exit(0 if d.get("error") else 1)' "$tmp/three.out" || echo 'no error field')"

# 4. -help with -json does not write to stdout.
"$binary" -json -h >"$tmp/four.out" 2>"$tmp/four.err"
report "json help exits 0" "$([ $? -eq 0 ] || echo "exit $?")"
report "json help leaves stdout empty" "$([ ! -s "$tmp/four.out" ] || echo 'stdout is not empty')"
report "json help prints usage on stderr" "$(grep -q 'Usage:' "$tmp/four.err" || echo 'no usage on stderr')"

# 5. The flags that print something of their own.
for flag in -times -checks -hints -mutate -try; do
	"$binary" test/collections/bytes -json -no-cache -jobs:2 $flag >"$tmp/five.out" 2>"$tmp/five.err"
	report "$flag keeps stdout JSON" "$(is_json "$tmp/five.out" || echo 'stdout is not JSON')"
done

# 6. Without -json the same output as before: the log on stdout, nothing on stderr.
"$binary" test/collections/bytes -no-cache -jobs:2 >"$tmp/six.out" 2>"$tmp/six.err"
report "plain run writes to stdout" "$(grep -q 'proved' "$tmp/six.out" || echo 'nothing on stdout')"
report "plain run leaves stderr empty" "$([ ! -s "$tmp/six.err" ] || echo 'stderr has text')"

[ $failed -eq 0 ] && echo "all of M1 holds"
exit $failed
