#!/bin/bash
# Wraps the upstream scorer: a full scoring run is also saved to /results.
here="$(cd "$(dirname "$0")" && pwd)"
full=true
for a in "$@"; do case $a in -q | --question | -h | --help | --list) full=false ;; esac; done
$full || exec "$here/ckad-score-upstream.sh" "$@"
tmp=$(mktemp)
"$here/ckad-score-upstream.sh" "$@" | tee "$tmp"
rc=${PIPESTATUS[0]}
exam=$(sed 's/\x1b\[[0-9;]*m//g' "$tmp" | awk '/^Exam ID:/{print $3; exit}')
if [ "$rc" = 0 ] && [ -n "$exam" ]; then
	out="/results/$(date +%Y%m%d-%H%M%S)-$exam"
	mkdir -p "$out"
	sed 's/\x1b\[[0-9;]*m//g' "$tmp" >"$out/score.txt"
	cp -r "$here/../exam/course" "$out/answers" 2>/dev/null
	find "$out/answers" -type d -empty -delete 2>/dev/null
fi
rm -f "$tmp"
exit "$rc"
