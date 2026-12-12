#!/usr/bin/env bash
# Signs and zips the built macOS plugins exactly as they are shipped on the
# Releases page. Used by both CI and the release workflow so CI validates the
# real release artifact.
#
# Usage: scripts/package_macos.sh <version-label> [artefacts-dir]
set -euo pipefail

label="${1:?usage: package_macos.sh <version-label> [artefacts-dir]}"
dir="${2:-build/AutoDuck_artefacts/Release}"
cd "$dir"

# Ad-hoc sign the whole bundle (Info.plist and resources sealed, not just the
# binary). Apple Silicon refuses to load unsigned code, and lipo'd universal
# binaries don't keep the linker's automatic ad-hoc signature.
for bundle in "AU/Auto-Duck.component" "VST3/Auto-Duck.vst3"; do
    codesign --force --deep --sign - "$bundle"
    codesign --verify --deep --strict --verbose=2 "$bundle"
done

lipo -info "AU/Auto-Duck.component/Contents/MacOS/Auto-Duck"

ditto -c -k --keepParent "AU/Auto-Duck.component" "Auto-Duck-${label}-macOS-AU.zip"
ditto -c -k --keepParent "VST3/Auto-Duck.vst3" "Auto-Duck-${label}-macOS-VST3.zip"
ls -la ./*.zip
