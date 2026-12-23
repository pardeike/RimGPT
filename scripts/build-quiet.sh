#!/usr/bin/env bash
# Runs scripts/workflow.py: tests, build, package and ZIP checks. The default
# configuration is Release. With RIMWORLD_MOD_DIR set, it also installs the mod.
# Prints "ok", or the failed step and the log path.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
mkdir -p .builds
log="$(mktemp "$root/.builds/build.log.XXXXXX")"
ln -sfn "$(basename "$log")" .builds/build.log
child=""
cancel() {
	if [[ -n "$child" ]]; then
		kill -TERM "$child" 2>/dev/null || true
		wait "$child" 2>/dev/null || true
	fi
	printf 'Failed: cancelled (exit %s). Log: %s\n' "$1" "$log"
	exit "$1"
}
trap 'cancel 130' INT
trap 'cancel 143' TERM

python3 -B scripts/workflow.py "$@" >"$log" 2>&1 &
child=$!
if wait "$child"; then
	printf 'ok\n'
else
	result=$?
	step="$(sed -n 's/^Step: //p' "$log" | tail -1)"
	printf 'Failed: %s (exit %s). Log: %s\n' "${step:-preflight}" "$result" "$log"
	tail -25 "$log"
	exit "$result"
fi
