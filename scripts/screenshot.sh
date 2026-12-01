#!/usr/bin/env bash
# Dev helper: open the plasmoid windowed (optionally straight on a detail page),
# screenshot it into build/shot-<page>.png and print QML warnings.
#   scripts/screenshot.sh            # home grid
#   scripts/screenshot.sh sound      # a detail page (wifi, sound, display, …)
# The page hook is injected into the *installed* copy only; sources stay untouched.
source "$(dirname "$0")/common.sh"
PAGE="${1:-home}"
mkdir -p "$PROJECT_DIR/build"
"$PROJECT_DIR/scripts/install.sh" >/dev/null 2>&1
INSTALLED="$HOME/.local/share/plasma/plasmoids/$PLUGIN_ID/contents/ui/FullRepresentation.qml"
if [ "$PAGE" != home ]; then
    sed -i "s|    Component.onCompleted: if (expanded) home.reveal()|    Component.onCompleted: { if (expanded) home.reveal(); openPage(\"$PAGE\") }|" "$INSTALLED"
fi
LOG="$PROJECT_DIR/build/shot-$PAGE.log"
timeout 9 plasmawindowed "$PLUGIN_ID" >"$LOG" 2>&1 &
spectacle -b -n -a -d 3000 -o "$PROJECT_DIR/build/shot-$PAGE.png" >/dev/null 2>&1
wait || true
"$PROJECT_DIR/scripts/install.sh" >/dev/null 2>&1   # restore clean install
grep -E "qml|rror|arning" "$LOG" | grep -v KPackageStructure || true
echo "$PROJECT_DIR/build/shot-$PAGE.png"
