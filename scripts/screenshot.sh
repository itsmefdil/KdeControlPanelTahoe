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
# spectacle grabs the *active* window. If something else had focus we would have
# captured another app — never keep that: the preview window is small, so reject
# anything larger than 1000px in either direction.
SHOT="$PROJECT_DIR/build/shot-$PAGE.png"
if [ -f "$SHOT" ]; then
    read -r W H < <(magick identify -format "%w %h\n" "$SHOT" 2>/dev/null || echo "0 0")
    if [ "$W" -gt 1000 ] || [ "$H" -gt 1000 ] || [ "$W" -eq 0 ]; then
        rm -f "$SHOT"
        echo "screenshot discarded: captured a different window (${W}x${H}); run again" >&2
        exit 1
    fi
fi
echo "$SHOT"
