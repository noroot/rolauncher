#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Builds a universal (Apple Silicon + Intel) RoLauncher.app and packages it as
# dist/RoLauncher-<version>-macos.zip plus a .sha256, ready to attach to a
# GitHub release. Publishing is a separate, manual step (see README).
set -euo pipefail
cd "$(dirname "$0")"

VERSION=$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)
NAME="RoLauncher-$VERSION-macos"
ZIP="dist/$NAME.zip"

cargo test --release --quiet
./bundle.sh --universal

mkdir -p dist
rm -f "$ZIP" "$ZIP.sha256"
# ditto keeps the bundle's symlinks, permissions and code signature intact.
ditto -c -k --keepParent target/release/RoLauncher.app "$ZIP"
(cd dist && shasum -a 256 "$NAME.zip" > "$NAME.zip.sha256")

echo
echo "Release artifacts:"
ls -lh "$ZIP" "$ZIP.sha256"
lipo -archs target/release/RoLauncher.app/Contents/MacOS/rolauncher | sed 's/^/Architectures: /'
echo
echo "Publish with:"
echo "  git tag v$VERSION && git push origin v$VERSION"
echo "  gh release create v$VERSION $ZIP $ZIP.sha256 --title \"RoLauncher $VERSION\" --generate-notes"
