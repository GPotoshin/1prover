#!/bin/sh
# What M3 promises: with -only:NAME, nothing is printed about other procedures.
# What NAME relies on is still proved; it is just not reported. ODIN_PROVER=path takes another binary.
binary=${ODIN_PROVER:-./odin-prover}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
[ -x "$binary" ] || { echo "there is no $binary"; exit 2; }
failed=0
report() { if [ -n "$2" ]; then echo "FAIL $1: $2"; failed=1; else echo "ok   $1"; fi; }

folder=test/toccata/counting_sort

# The names on the indented lines, which are the only place a procedure is named as a result.
named() { python3 - "$1" <<'PY'
import re, sys
for line in open(sys.argv[1]):
    m = re.match(r"^  (\w+) +(proved|not proved|not verified|trusted|supposed|not broken|never ran)\b", line)
    if m: print(m.group(1))
PY
}

# 1. One name: only that one is listed, and the count follows the list.
"$binary" $folder -only:counting_sort -all -no-cache -jobs:2 >"$tmp/one.out" 2>"$tmp/one.err"
report "only one name is listed" "$(names=$(named "$tmp/one.out"); [ "$names" = counting_sort ] || echo "listed: $(echo $names)")"
report "the count follows the list" "$(grep -q '1 procedures and lemmas: 1 proved' "$tmp/one.out" || echo "$(tail -3 "$tmp/one.out" | head -1)")"
report "the file line says 1 proved" "$(grep -qE '\.odin +[0-9.]+ m?s +1 proved' "$tmp/one.out" || echo 'the file line is not 1 proved')"
report "no other name is printed at all" "$(grep -qE 'emit_counts_out|count_below|count_into' "$tmp/one.out" && echo 'a helper is still printed' || true)"

# 2. Two names.
"$binary" $folder -only:count_into,emit_counts_out -all -no-cache -jobs:2 >"$tmp/two.out" 2>&1
report "two names are both listed" "$(names=$(named "$tmp/two.out"); [ "$names" = "count_into
emit_counts_out" ] || echo "listed: $(echo $names)")"

# 3. Without -all the chosen one is still printed.
"$binary" $folder -only:emit_counts_out -no-cache -jobs:2 >"$tmp/three.out" 2>&1
report "the chosen one is printed without -all" "$(named "$tmp/three.out" | grep -qx emit_counts_out || echo 'not listed')"

# 4. JSON has only the chosen theorem.
"$binary" $folder -only:counting_sort -json -no-cache -jobs:2 >"$tmp/four.out" 2>/dev/null
report "JSON has only the chosen theorem" "$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));names=[t["name"] for t in d["theorems"]];sys.exit(0 if names==["counting_sort"] else 1)' "$tmp/four.out" || echo 'JSON lists others')"
report "JSON summary follows the list" "$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));sys.exit(0 if d["summary"]=="1 proved" else 1)' "$tmp/four.out" || echo 'summary does not say 1 proved')"

# 5. A name that isn't there is a failure.
"$binary" $folder -only:nope -no-cache >"$tmp/five.out" 2>"$tmp/five.err"
report "unknown name exits 1" "$([ $? -eq 1 ] || echo "exit $?")"
report "unknown name says so on stderr" "$(grep -q "there is no procedure or lemma 'nope'" "$tmp/five.err" || echo 'no message')"

# 6. A chosen one that fails is listed, and what it relies on is not.
"$binary" test/wrong/circles.odin -only:down_wrong -all -no-cache -jobs:2 >"$tmp/six.out" 2>&1
report "failing chosen one is listed" "$(named "$tmp/six.out" | grep -qx down_wrong || echo 'not listed')"
report "failing run exits 1" "$([ "$("$binary" test/wrong/circles.odin -only:down_wrong -no-cache -jobs:2 >/dev/null 2>&1; echo $?)" = 1 ] || echo 'exit is not 1')"

# 7. Without -only nothing changes.
"$binary" $folder -all -no-cache -jobs:2 >"$tmp/seven.out" 2>&1
report "without -only every procedure is still listed" "$([ "$(named "$tmp/seven.out" | wc -l | tr -d ' ')" = 11 ] || echo "listed $(named "$tmp/seven.out" | wc -l | tr -d ' ')")"

[ $failed -eq 0 ] && echo "all of M3 holds"
exit $failed
