#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Builds target/release/RoLauncher.app (ad-hoc signed).
#   ./bundle.sh              native architecture only
#   ./bundle.sh --universal  Apple Silicon + Intel in one binary (for releases)
set -euo pipefail
cd "$(dirname "$0")"

VERSION=$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)
APP=target/release/RoLauncher.app
# Match LSMinimumSystemVersion in resources/Info.plist.
export MACOSX_DEPLOYMENT_TARGET=11.0

if [[ "${1:-}" == "--universal" ]]; then
    for target in aarch64-apple-darwin x86_64-apple-darwin; do
        cargo build --release --target "$target"
    done
    BINARY=target/release/rolauncher-universal
    lipo -create -output "$BINARY" \
        target/aarch64-apple-darwin/release/rolauncher \
        target/x86_64-apple-darwin/release/rolauncher
else
    cargo build --release
    BINARY=target/release/rolauncher
fi

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BINARY" "$APP/Contents/MacOS/rolauncher"
cp resources/AppIcon.icns "$APP/Contents/Resources/"
sed "s/__VERSION__/$VERSION/g" resources/Info.plist > "$APP/Contents/Info.plist"
codesign --force --sign - "$APP" >/dev/null
echo "Built $APP"
