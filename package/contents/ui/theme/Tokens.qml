pragma Singleton

import QtQuick
import org.kde.kirigami as Kirigami

// Single source of truth for sizes, colors and motion.
// Components must never hardcode a size/color/duration — add a token here instead.
QtObject {
    id: tk

    // ── Inputs (bound from main.qml / FullRepresentation.qml) ─────────────
    property real scale: 1.0
    property real tileOpacity: 1.0
    property bool animationsEnabled: true
    property bool revealEnabled: true

    property color textColor: "#ffffff"
    property color backgroundColor: "#1e1e1e"
    property color accentColor: "#3d8af7"

    // ── Helpers ───────────────────────────────────────────────────────────
    function px(v) { return Math.round(v * scale) }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    function luminance(c) { return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b }

    // Grid math: position of column/row `i`, and size of a tile spanning `n` cells.
    function pos(i) { return padding + i * (cell + gap) }
    function span(n) { return n * cell + (n - 1) * gap }

    readonly property bool dark: luminance(backgroundColor) < 0.5

    // ── Size ──────────────────────────────────────────────────────────────
    readonly property int columns: 4
    property int rows: 5                          // set by HomePage from the tile layout
    readonly property int cell: px(70)
    readonly property int gap: px(10)
    readonly property int padding: px(6)          // Plasma's dialog adds its own margin on top
    readonly property int popupWidth: padding * 2 + span(columns)
    readonly property int popupHeight: padding * 2 + span(rows)

    readonly property int radiusModule: px(24)
    readonly property int radiusSmall: Math.round(cell / 2)
    readonly property int radiusRow: px(10)
    readonly property int tileInset: px(12)
    readonly property int toggleSize: px(32)
    readonly property int iconSize: px(18)
    readonly property int sliderTrack: px(26)
    readonly property int listRowHeight: px(40)
    readonly property int spacingSmall: px(4)
    readonly property int spacing: px(8)

    // ── Typography ────────────────────────────────────────────────────────
    readonly property int titleSize: px(13)
    readonly property int subtitleSize: px(11)
    readonly property int headerSize: px(15)

    // ── Color ─────────────────────────────────────────────────────────────
    readonly property color textSecondary: alpha(textColor, dark ? 0.6 : 0.55)

    readonly property color tileBg: dark ? Qt.rgba(1, 1, 1, 0.08 * tileOpacity) : Qt.rgba(1, 1, 1, 0.60 * tileOpacity)
    readonly property color tileBgHover: dark ? Qt.rgba(1, 1, 1, 0.12 * tileOpacity) : Qt.rgba(1, 1, 1, 0.75 * tileOpacity)
    readonly property color tileBorder: dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06)
    readonly property color tileHighlight: dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(1, 1, 1, 0.45)
    readonly property color tileShadow: Qt.rgba(0, 0, 0, dark ? 0.22 : 0.08)

    readonly property color toggleOff: dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.07)
    readonly property color toggleOffHover: dark ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(0, 0, 0, 0.11)
    readonly property color iconOn: "#ffffff"

    readonly property color sliderTrackColor: dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color sliderFill: dark ? Qt.rgba(1, 1, 1, 0.92) : "#ffffff"
    readonly property color sliderIconOnFill: Qt.rgba(0, 0, 0, 0.6)
    readonly property color knobBorder: Qt.rgba(0, 0, 0, 0.12)

    readonly property color separator: alpha(textColor, 0.10)
    readonly property color focusRing: accentColor

    // ── Motion ────────────────────────────────────────────────────────────
    readonly property bool motion: animationsEnabled && Kirigami.Units.longDuration > 0
    readonly property int fast: motion ? 120 : 0
    readonly property int normal: motion ? 220 : 0
    readonly property int page: motion ? 320 : 0
    readonly property int stagger: motion ? 15 : 0
    readonly property real pressScale: 0.96
}
