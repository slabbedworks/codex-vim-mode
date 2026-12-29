#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source ./common.sh
if [[ ! -e "$app" ]]; then echo "VimMode is absent."; exit 0; fi
check_identity
if running; then fail "Quit VimMode from the menu bar before removing it."; fi
[[ -d "$HOME/.Trash" ]] || fail "Trash unavailable. Move $app to Trash manually."
trash=$(mktemp -d "$HOME/.Trash/VimMode.XXXXXX")
mv "$app" "$trash/VimMode.app"
echo "Moved VimMode to Trash. Remove its Accessibility entry in System Settings."
