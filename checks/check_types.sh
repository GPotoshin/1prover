#!/bin/sh
# Casts, shifts, constants, defaults and conversions: Odin runs them, and 1prover has to agree.
# From the root of the project: sh checks/check_types.sh ./1prover
set -eu
binary=${1:-./1prover}
audit=$(dirname "$0")/guards/types
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for name in casts shift edge constant defaults conversions; do
	odin run "$audit/$name" -out:"$tmp/$name-bin" -thread-count:2
done
mkdir "$tmp/controls" "$tmp/home"
sed -e '/^main ::/,$d' -e 's/ensures result ==/ensures result !=/' -e 's/ :: proc(/_wrong :: proc(/' "$audit/casts/check.odin" > "$tmp/controls/check.odin"
failed=0
for name in casts controls logic shift edge left constant defaults conversions; do
	dir=$audit/$name
	case $name in
		casts) count=10 ;;
		controls) count=10; dir=$tmp/controls ;;
		logic|edge) count=9 ;;
		shift) count=4 ;;
		left|constant) count=2 ;;
		defaults) count=6 ;;
		conversions) count=20 ;;
	esac
	status=0
	HOME="$tmp/home" "$binary" "$dir" -jobs:2 -cache:refresh -all > "$tmp/log" 2>&1 || status=$?
	if [ "$status" -gt 1 ] || ! awk -v expected="$count" -v suite="$name" '
		/^  [^ ]+ +((not )?proved|wrong) +[0-9]/ {
			n++
			if (($1 ~ /_wrong$/) != ($2 != "proved")) { print suite, $0; bad=1 }
		}
		END { print suite, n+0, "verdicts"; exit (bad || n != expected) }
	' "$tmp/log"; then
		cat "$tmp/log"
		failed=1
	fi
done
exit "$failed"
