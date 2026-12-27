#!/bin/sh
# From the repository root, run sh odin-prover_formalisation/check.sh [path-to-odin-prover].
# Check the actual source, including the dependency from core:strings. Every
# requested contract must prove unconditionally, with no trust or cached proof.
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
    if row["result"] != "proved" or row["from_cache"] or "if it terminates" in row["notes"]:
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
witnesses="atoms_in"
# These three were blocked here on purpose until 27 December: u128 was not a type the prover knew, and a struct with
# a slice field could not be used at all, which covered Attempt, Type and Time. Both work now, so all three are asked
# for as proved. That makes this list the one place where a stale expectation could hide a regression: a false
# contract on the same procedures (Probe in HISTORY/FRICTIONS_AND_FIXES.md) is still not proved, which is the check
# that they are not vacuous.
power="power_modulo size_of_type time_for"
limits=""
check core "$core" "$dir/core.odin-prover"
check more "$more" "$dir/more.odin-prover"
check samples "$samples" "$dir/samples.odin-prover"
check witnesses "$witnesses" "$dir/witnesses.odin-prover"
check power "$power" "$dir/limits.odin-prover" -only:power_modulo,size_of_type,time_for

# The folder and mixed checks include the limits targets, which are blocked on purpose.
# Check that the core+more+samples+witnesses targets prove and the limits targets do not.
# odin-prover exits non-zero when something is not verified, so we cannot use || exit 1 here.
check_folder() {
	name=$1
	shift
	"$binary" "$@" -all -no-cache -json >"$tmp/results" 2>"$tmp/log" || true
	python3 - "$tmp/results" "$name" "$core" "$more" "$samples" "$witnesses" "$power" "$limits" <<'PY'
import json, sys
path, name, core, more, samples, witnesses, power, limits = sys.argv[1:]
with open(path) as f:
    report = json.load(f)
rows = {t["name"]: t for t in report["theorems"]}
expected_proved = sorted((core + " " + more + " " + samples + " " + witnesses + " " + power).split())
expected_blocked = sorted(limits.split())
for n in expected_proved:
    if n not in rows:
        sys.exit(f"{name}: missing {n}")
    if rows[n]["result"] != "proved":
        sys.exit(f"{name}: {n} is {rows[n]['result']}, expected proved")
for n in expected_blocked:
    if n not in rows:
        sys.exit(f"{name}: missing {n}")
    if rows[n]["result"] == "proved":
        sys.exit(f"{name}: {n} unexpectedly proved")
print(name, report["summary"])
PY
}
check_folder folder "$dir"
# Multiple arguments, including aliases for the same file, form a set.
check_folder mixed "$dir/more.odin-prover" "$dir" "$PWD/$dir/core.odin-prover"
