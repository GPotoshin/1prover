#!/bin/sh
# Checks one folder with a test, from the root of the project:
#
#	sh playground/opus_codex/try.sh playground/mistral/or_else
#
# First the program itself has to run. Then odin-prover has a minute for the proofs, once as always and once without its examples and without lemmas
# that nobody named, because an example that is found early would hide that there is a proof of something false too.
# Everything whose name ends with _wrong has to be false. ODIN_PROVER=path takes another binary than ./odin-prover.
folder=${1:?which folder?}
binary=${ODIN_PROVER:-./odin-prover}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
[ -x "$binary" ] || { echo "There is no $binary at the moment. Opus builds it, so ask in your log and write the next test meanwhile."; exit 2; }

minute() { perl -e '$p = fork; if (!$p) { setpgrp(0, 0); exec @ARGV } $SIG{ALRM} = sub { print "STOPPED after a minute\n"; kill "KILL", -$p; exit 1 }; alarm 60; waitpid $p, 0; exit($? >> 8)' "$@"; }

if ls "$folder"/*.odin >/dev/null 2>&1; then
	echo "== 1. odin run $folder"
	odin run "$folder" -out:"$tmp/run" -thread-count:2 || { echo "== The program doesn't run, so there is nothing to prove yet."; exit 1; }
fi
echo "== 2. $binary $folder"
HOME="$tmp" minute "$binary" "$folder" -all -no-cache -jobs:2 > "$tmp/first" 2>&1
grep -v '^$' "$tmp/first"
echo "== 3. The same without examples and lemmas, only to find something false that is proved. What is right may fail here"
HOME="$tmp" minute "$binary" "$folder" -all -no-cache -jobs:2 -without:examples,lemmas > "$tmp/second" 2>&1
grep "_wrong  *proved\|STOPPED" "$tmp/second"
awk '
	/^  [^ ]+ +proved/ && $1 ~ /_wrong$/ { bug[$1] = 1; next }
	FILENAME != first { next }
	/^  [^ ]+ +proved/ { right++; next }
	/^  [^ ]+ +(not|wrong)/ { if ($1 ~ /_wrong$/) refused++; else open = open " " $1 }
	END {
		for (name in bug) bugs = bugs " " name
		if (bugs != "") print "== SOMETHING FALSE IS PROVED:" bugs ". That is the most important thing you can find, write it into mistral.md now."
		print "== " right + 0 " right and proved, " refused + 0 " false and not proved, right but not proved:" (open == "" ? " none" : open)
	}
' first="$tmp/first" "$tmp/first" "$tmp/second"
