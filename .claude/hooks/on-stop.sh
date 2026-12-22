#!/usr/bin/env bash
# Stop hook: when the working tree has changes, run scripts/check.sh before
# Claude ends its turn. A failure blocks the stop (exit 2) and feeds the end of
# the log back to Claude. After 3 failures in a row it stops blocking, so a
# check that cannot be fixed in this session does not trap Claude in a loop.
set -uo pipefail

cat >/dev/null # Drain the hook input; this script does not need it.

root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel)}"
cd "$root" || { echo "on-stop: cannot cd to $root"; exit 0; }

if [ -z "$(git status --porcelain)" ]; then
	echo "on-stop: clean tree, nothing to check"
	exit 0
fi

state_dir="$(git rev-parse --absolute-git-dir)"
counter="$state_dir/claude-stop-failures"
log="$state_dir/claude-check.log"
max_failures=3

if scripts/check.sh >"$log" 2>&1; then
	rm -f "$counter"
	echo "on-stop: check.sh passed"
	exit 0
fi

failures=$(( $(cat "$counter" 2>/dev/null || echo 0) + 1 ))

if [ "$failures" -ge "$max_failures" ]; then
	rm -f "$counter"
	echo "on-stop: check.sh failed $failures times in a row; not blocking again. Log: $log" >&2
	echo "on-stop: giving up after $failures failures"
	exit 0
fi

echo "$failures" >"$counter"
{
	echo "scripts/check.sh failed (attempt $failures of $max_failures). Fix it before you stop. Last 80 lines of $log:"
	tail -n 80 "$log"
} >&2
echo "on-stop: check.sh failed"
exit 2
