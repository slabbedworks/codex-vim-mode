#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source ./common.sh
if [[ -e "$app" ]]; then
    check_identity
    if running; then fail "Quit VimMode from its menu bar before rebuilding."; fi
fi
xcrun --find swiftc >/dev/null || fail "Install the Xcode Command Line Tools first."
mkdir -p "$(dirname "$app")"
tmp=$(mktemp -d "$(dirname "$app")/.vimmode.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
cd ../native/VimMode
swiftc Motions.swift Tests.swift -o "$tmp/test"
"$tmp/test"
swiftc Motions.swift Keys.swift KeyTests.swift -o "$tmp/keys"
"$tmp/keys"
swiftc Motions.swift EditorTests.swift -o "$tmp/editor"
"$tmp/editor"
swiftc Focus.swift FocusTests.swift -o "$tmp/focus"
"$tmp/focus"
out="$tmp/VimMode.app"
mkdir -p "$out/Contents/MacOS"
cp Info.plist "$out/Contents/"
swiftc -O Motions.swift Keys.swift Focus.swift Detection.swift main.swift -o "$out/Contents/MacOS/VimMode"
codesign --force --sign - "$out"
codesign --verify --strict "$out"
if [[ -e "$app" ]]; then
    check_identity
    if running; then fail "Quit VimMode before installing."; fi
    mv "$app" "$tmp/previous.app"
fi
if ! mv "$out" "$app"; then
    if [[ -d "$tmp/previous.app" ]]; then
        trap - EXIT
        echo "Recover the previous build from $tmp/previous.app if needed." >&2
        mv "$tmp/previous.app" "$app"
    fi
    fail "Could not install VimMode."
fi
echo "Installed $app"
