#!/usr/bin/env bash 

entry="${1:?usage: bwp <entry-name> <timeout-in-sec;default-30>}"
timeout=""

if [[ $2 =~ ^[0-9]+$ ]]; then
    timeout="${2}s"
else 
    timeout="30s"
fi

secret="$(bwp-ask "$entry")" || exit 1
trap 'echo "" | wl-copy; echo "bwp: clipboard cleaned"' EXIT
printf %s "$secret" | wl-copy 

echo "bwp: wl clipboard will be cleaned in ${timeout}"
sleep $timeout 

