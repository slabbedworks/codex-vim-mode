#!/bin/bash
# Exercise the installed plugin cache without touching the user's profile or helper.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export CODEX_HOME="$tmp/codex"
export VIMMODE_DEST="$tmp/Build Test/VimMode.app"
mkdir -p "$CODEX_HOME" "$tmp/home/.Trash"
codex plugin marketplace add "$PWD"
codex plugin add vim-mode@slabbedworks
packages=("$CODEX_HOME"/plugins/cache/slabbedworks/vim-mode/*)
[[ ${#packages[@]} == 1 ]]
root=${packages[0]}
diff -r plugins/vim-mode "$root"
scripts="$root/scripts"
bash "$scripts/install.sh"
codesign --verify --strict "$VIMMODE_DEST"
bash "$scripts/diagnose.sh" | grep -F 'App signature verified'
HOME="$tmp/home" bash "$scripts/uninstall.sh"
[[ ! -e "$VIMMODE_DEST" ]]
find "$tmp/home/.Trash" -name VimMode.app | grep -q .
mkdir -p "$VIMMODE_DEST/Contents"
cp "$root/native/VimMode/Info.plist" "$VIMMODE_DEST/Contents/"
/usr/libexec/PlistBuddy -c 'Set :CFBundleIdentifier example.foreign' "$VIMMODE_DEST/Contents/Info.plist"
for action in install start uninstall; do
    if HOME="$tmp/home" bash "$scripts/$action.sh" >"$tmp/result" 2>&1; then
        echo "Unexpected success for $action on a foreign bundle" >&2
        exit 1
    fi
    grep -q 'Unrecognized app' "$tmp/result"
    [[ -f "$VIMMODE_DEST/Contents/Info.plist" ]]
done
codex plugin remove vim-mode@slabbedworks
codex plugin marketplace remove slabbedworks
echo "Plugin smoke test passed"
