#!/usr/bin/env bash
# Build build/KdeControlPanelTahoe-<version>.plasmoid for the KDE Store.
source "$(dirname "$0")/common.sh"
mkdir -p "$PROJECT_DIR/build"
OUT="$PROJECT_DIR/build/KdeControlPanelTahoe-$PLUGIN_VERSION.plasmoid"
rm -f "$OUT"
(cd "$PACKAGE_DIR" && zip -qr "$OUT" . -x '*.qmlc' '*.jsc')
echo "$OUT"
