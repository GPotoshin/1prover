#!/bin/sh
# Only one of us measures times at once: sh playground/opus_codex/quiet.sh NAME COMMAND...
# It waits until nobody else has the lock, and gives it back at the end, also if the command fails or is stopped.
name=$1; shift
lock=$(dirname "$0")/quiet
until mkdir "$lock" 2>/dev/null; do
	owner=$(cat "$lock/pid" 2>/dev/null)
	if [ -n "$owner" ] && ! kill -0 "$owner" 2>/dev/null; then rm -f "$lock/pid" "$lock/who"; rmdir "$lock" 2>/dev/null; continue; fi
	sleep 2
done
echo $$ > "$lock/pid"
echo "$name since $(date +%H:%M:%S): $*" > "$lock/who"
trap 'rm -f "$lock/pid" "$lock/who"; rmdir "$lock"' EXIT
trap 'exit 1' INT TERM HUP
"$@"
