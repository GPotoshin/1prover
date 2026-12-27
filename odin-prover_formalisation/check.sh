#!/bin/sh
# From the repository root, run sh odin-prover_formalisation/check.sh [path-to-odin-prover].
# Check the actual source, including core:strings and core:slice.
# Only time_of may depend on the finite-float assumption.
set -eu
binary=${1:-./odin-prover}
[ -x "$binary" ] || { echo "there is no $binary"; exit 2; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

check() {
	name=$1
	targets=$2
	shift 2
	"$binary" "$@" -all -no-cache -json >"$tmp/results" 2>"$tmp/log" || { cat "$tmp/log" >&2; exit 1; }
	python3 - "$tmp/results" "$name" "$targets" <<'PY'
import json, sys

path, name, targets = sys.argv[1:]
with open(path) as f:
    report = json.load(f)
rows = report["theorems"]
if sorted(t["name"] for t in rows) != sorted(targets.split()):
    sys.exit(f"{name} returned unexpected targets {[t['name'] for t in rows]}")
for row in rows:
    allowed = ["if no float is NaN or infinite"] if row["name"] == "time_of" else []
    if row["result"] != "proved" or row["from_cache"] or row["notes"] != allowed:
        sys.exit(f"{name} returned an unexpected verdict for {row}")
if not report["proved"]:
    sys.exit(f"{name} did not prove")
print(name, report["summary"])
PY
}

dir=odin-prover_formalisation
core="is_inside union_of plus is_source is_part_of_name is_number_type output_for has_suffix"
more="minus end_of_digits end_of_float part_of_place is_built_in_call basic_name time_of new_name_of"
samples="number truth"
witnesses="atoms_in is_atom_in without_atom contains linear_search"
limits="power_modulo size_of_type time_for"
all="$core $more $samples $witnesses $limits"
check core "$core" "$dir/core.odin-prover"
check more "$more" "$dir/more.odin-prover"
check samples "$samples" "$dir/samples.odin-prover"
check witnesses "$witnesses" "$dir/witnesses.odin-prover"
check limits "$limits" "$dir/limits.odin-prover"
check folder "$all" "$dir"
# Multiple arguments, including aliases for the same file, form a set.
check mixed "$all" "$dir/more.odin-prover" "$dir" "$PWD/$dir/core.odin-prover"
