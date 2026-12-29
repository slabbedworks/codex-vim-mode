#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source ./common.sh
echo "macOS $(sw_vers -productVersion) • $(uname -m)"
if xcode-select -p >/dev/null 2>&1; then echo "Developer tools configured"; else echo "Developer tools missing"; fi
if [[ ! -e "$app" ]]; then echo "VimMode not installed at $app"; exit 0; fi
echo "Bundle: $(plist CFBundleIdentifier) • version $(plist CFBundleShortVersionString)"
if running; then echo "VimMode running"; else echo "VimMode stopped"; fi
if [[ "$(plist CFBundleIdentifier)" != "$identity" ]]; then
    echo "Different bundle identity. This installation is unmanaged and will be left alone."
    exit 0
fi
codesign --verify --strict "$app"
echo "App signature verified. Check the VimMode menu for Accessibility and editor focus status."
