#!/usr/bin/env bash
# Starts a desktop build, lets it run for some frames, and fails on any error.
#
#   [FRAMES=240] build/desktop-smoke-test.sh <program> [arguments for the engine ...]
#
# Godot ends with 0 even after script errors, so the log decides.
set -euo pipefail

program=${1:?usage: desktop-smoke-test.sh <program> [arguments ...]}
shift
log=$(mktemp)
trap 'rm -f "$log"' EXIT

status=0
timeout 300 "$program" "$@" --fixed-fps 60 --quit-after "${FRAMES:-240}" > "$log" 2>&1 || status=$?
cat "$log"
if [ "$status" -ne 0 ]; then
	echo "::error::The game ended with $status."
	exit 1
fi
if ! grep -q "^Godot Engine" "$log"; then
	echo "::error::The game said nothing, so nothing is known about it."
	exit 1
fi
# The music still plays when the game is told to quit, and Godot reports it as left behind.
errors=$(grep -E "ERROR|Parse Error" "$log" | grep -vE "ERROR: 2 resources still in use at exit" || true)
if [ -n "$errors" ]; then
	echo "::error::The game started with errors: $(head -n 1 <<< "$errors")"
	exit 1
fi
echo "The game started without errors."
