#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source ./common.sh
check_identity
codesign --verify --strict "$app"
if running; then echo "VimMode already running. Check the menu bar for status."; exit 0; fi
log=$(mktemp)
trap 'rm -f "$log"' EXIT
open --stdout "$log" "$app" --args --startup-check
for ((i=0; i<40; i++)); do
    if [[ -s "$log" ]] && running; then
        grep -E '^Accessibility: (authorized|permission required)$' "$log"
        exit 0
    fi
    sleep 0.15
done
fail "Could not verify startup. Check the VimMode menu bar item."
