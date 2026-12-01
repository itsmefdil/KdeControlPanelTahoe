#!/usr/bin/env bash
# Dev helper: render the popup (optionally on a detail page) into a PNG and print QML warnings.
#   scripts/screenshot.sh                 # home grid, real system data
#   scripts/screenshot.sh sound           # a detail page (wifi, bluetooth, airdrop, nowplaying,
#                                         #   focus, display, sound)
#   scripts/screenshot.sh --demo wifi     # neutral demo data (dev/demo) — use for README images
#
# The plasmoid renders *itself* with grabToImage: the image is exactly the popup
# (Tokens.popupWidth × popupHeight) and can never contain other windows.
# Hooks are injected into the *installed* copy only; the sources stay untouched,
# and a clean install is restored afterwards.
source "$(dirname "$0")/common.sh"
DEMO=0
if [ "${1:-}" = "--demo" ]; then DEMO=1; shift; fi
PAGE="${1:-home}"
mkdir -p "$PROJECT_DIR/build"
NAME="shot-$PAGE"; [ "$DEMO" = 1 ] && NAME="demo-$PAGE"
OUT="$PROJECT_DIR/build/$NAME.png"
LOG="$PROJECT_DIR/build/$NAME.log"
rm -f "$OUT"

"$PROJECT_DIR/scripts/install.sh" >/dev/null 2>&1
UI="$HOME/.local/share/plasma/plasmoids/$PLUGIN_ID/contents/ui"
if [ "$DEMO" = 1 ]; then
    cp "$PROJECT_DIR/dev/demo/Backends.qml" "$PROJECT_DIR/dev/demo/cover.png" "$UI/backends/"
fi

PAGE="$PAGE" OUT="$OUT" python3 - "$UI/FullRepresentation.qml" <<'PY'
import os, sys
path = sys.argv[1]
src = open(path).read()
anchor = "    Component.onCompleted: if (expanded) home.reveal()"
assert anchor in src, "FullRepresentation.qml changed: update scripts/screenshot.sh"
page = os.environ["PAGE"]
open_page = "" if page == "home" else f'openPage("{page}");'
hook = f'''    Component.onCompleted: {{ if (expanded) home.reveal(); {open_page} shotTimer.start(); }}
    Rectangle {{
        id: shotFrame
        z: -1
        width: Tokens.popupWidth
        height: Tokens.popupHeight
        radius: Tokens.px(14)
        color: Kirigami.Theme.backgroundColor
    }}
    Timer {{
        id: shotTimer
        interval: 2500
        onTriggered: {{
            stack.parent = shotFrame;
            Qt.callLater(() => shotFrame.grabToImage(r => {{
                r.saveToFile("{os.environ["OUT"]}");
                console.log("SHOT saved");
            }}));
        }}
    }}'''
open(path, "w").write(src.replace(anchor, hook))
PY

timeout 6 plasmawindowed "$PLUGIN_ID" >"$LOG" 2>&1 || true
"$PROJECT_DIR/scripts/install.sh" >/dev/null 2>&1   # restore clean install
grep -E "qml|rror|arning" "$LOG" | grep -vE "KPackageStructure|SHOT saved" || true
if [ ! -f "$OUT" ]; then
    echo "no screenshot produced, see $LOG" >&2
    exit 1
fi
echo "$OUT"
