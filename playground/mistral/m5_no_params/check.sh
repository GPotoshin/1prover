#!/bin/sh
# What M5 promises: a WRONG run of a procedure without parameters says what it returns.
# ODIN_PROVER=path takes another binary than ./odin-prover.
binary=${ODIN_PROVER:-./odin-prover}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
[ -x "$binary" ] || { echo "there is no $binary"; exit 2; }

"$binary" playground/mistral/m5_no_params -all -no-cache -jobs:2 >"$tmp/log" 2>&1
"$binary" playground/mistral/m5_no_params -json -all -no-cache -jobs:2 >"$tmp/json" 2>/dev/null

python3 - "$tmp/log" "$tmp/json" <<'PY'
import json, re, sys

failed = 0
def ok(name, condition, why):
    global failed
    if condition: print("ok  ", name)
    else: print("FAIL", name, ":", why); failed = 1

log = open(sys.argv[1]).read()
report = json.load(open(sys.argv[2]))

# The lines under one WRONG message, until the next message or blank line.
def block(theorem, needle=""):
    lines = log.splitlines()
    for i, line in enumerate(lines):
        if f": WRONG in {theorem}:" in line and needle in line:
            out = []
            for more in lines[i+1:]:
                if more.startswith("  ") or more.startswith("     "): out.append(more.strip())
                elif more == "": continue
                else: break
            return out
    return None

b = block("seven")
ok("a procedure without parameters says what it returns", b is not None and any(l == "it returns 3" for l in b), b)
b = block("greeting")
ok("a string result is quoted", b is not None and any(l == 'it returns "hi"' for l in b), b)
b = block("nothing")
ok("a named result says its value", b is not None and any(l == "it returns 0" for l in b), b)
b = block("nothing_at_all")
ok("no result, so nothing is claimed", b is not None and not any(l.startswith("it returns") for l in b), b)
b = block("with_one")
ok("a parameter is still shown the old way", b is not None and any(l == "with x = 1, it returns 3" for l in b), b)
b = block("loop_break")
ok("a return in a loop still says what it returns", b is not None and any(l == "it returns 3" for l in b), b)
b = block("loop_break", "invariant")
ok("a break before the return does not claim one", b is not None and not any(l.startswith("it returns") for l in b), b)

messages = {m["theorem"]: m for m in report["messages"] if m["kind"] == "WRONG"}
ok("JSON has the result as a detail", "it returns 3" in messages.get("seven", {}).get("details", []),
   messages.get("seven", {}).get("details"))
ok("JSON has the quoted string", 'it returns "hi"' in messages.get("greeting", {}).get("details", []),
   messages.get("greeting", {}).get("details"))

sys.exit(failed)
PY
result=$?
[ $result -eq 0 ] && echo "all of M5 holds"
exit $result
