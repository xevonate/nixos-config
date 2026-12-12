#!/usr/bin/env bash
entry="${1:?usage: bwp <entry-name>}"
echo "bwp will ask for: $entry" >&2

session="$(bw unlock --raw)" && [ -n "$session" ] || exit 1

bw sync --session "$session" >/dev/null
bw get password "$entry" --session "$session"
rc=$?

bw lock >/dev/null
exit $rc

