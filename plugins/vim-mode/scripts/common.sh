#!/bin/bash
set -euo pipefail
app=${VIMMODE_DEST:-"$HOME/Applications/VimMode.app"}
identity=com.slabbedworks.VimMode
fail() { echo "$*" >&2; exit 1; }
[[ "$(uname -s)" == Darwin ]] || fail "VimMode requires macOS."
[[ "$app" = /*/VimMode.app && ! -L "$app" ]] || fail "Use an absolute destination ending in /VimMode.app, without a symlink."
plist() { /usr/libexec/PlistBuddy -c "Print :$1" "$app/Contents/Info.plist"; }
check_identity() {
    [[ -d "$app" && "$(plist CFBundleIdentifier)" == "$identity" ]] ||
        fail "Unrecognized app at $app. Leave it in place or move it aside manually."
}
running() {
    local pid
    for pid in $(pgrep -x VimMode || true); do
        if [[ "$(ps -p "$pid" -o comm= || true)" == "$app/Contents/MacOS/VimMode" ]]; then
            return 0
        fi
    done
    return 1
}
