#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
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
mkdir -p "$HOME/Applications"
ditto "$out" "${VIMMODE_DEST:-$HOME/Applications/VimMode.app}"
