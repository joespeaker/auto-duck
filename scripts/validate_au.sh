#!/usr/bin/env bash
# Installs an AU from a release-style zip and runs Apple's auval on it, the
# same validation Logic Pro performs before it will show a plugin.
#
# Usage: scripts/validate_au.sh <path-to-AU-zip>
set -euo pipefail

zip="${1:?usage: validate_au.sh <path-to-AU-zip>}"
work="$(mktemp -d)"
ditto -x -k "$zip" "$work"
component="$work/Auto-Duck.component"
binary="$component/Contents/MacOS/Auto-Duck"

echo "== Binary"
file "$binary"
otool -l "$binary" | grep -A4 -E 'LC_BUILD_VERSION|LC_VERSION_MIN' || true

echo "== Signature"
codesign -dv "$component" 2>&1 || true
codesign --verify --deep --strict --verbose=2 "$component" 2>&1 || true

echo "== auval"
dest="$HOME/Library/Audio/Plug-Ins/Components"
mkdir -p "$dest"
rm -rf "$dest/Auto-Duck.component"
cp -R "$component" "$dest/"
killall -9 AudioComponentRegistrar 2>/dev/null || true
sleep 2
auval -v aufx Adck Jspk
