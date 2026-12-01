import QtQuick
import "../tiles"
import "../theme"

// The tile grid. Tiles are placed with exact grid math (Tokens.pos / Tokens.span)
// instead of a Layout so every edge lines up to the pixel.
//
// Default arrangement (all tiles on):
//   col:   0     1     2     3
//   row 0 [ Connectivity ][ Now Playing ]
//   row 1 [   (2×2)      ][   (2×2)     ]
//   row 2 [ Focus (2×1)  ][Stage][Mirror]
//   row 3 [ Display (4×1)               ]
//   row 4 [ Sound   (4×1)               ]
//
// Hidden tiles (by setting, or because their backend is missing) are skipped and the
// rest is packed in order into the first free slot. A gap can only remain where no
// remaining tile fits (e.g. next to a 2×2 when only 4×1 sliders are left).
Item {
    id: grid

    property QtObject backends
    property var config            // Plasmoid.configuration

    signal openPage(string name)
    signal closeRequested()

    function cfg(key) {
        return !config || config[key] !== false;
    }

    // Tile order and size; `show` decides whether it takes part in the layout.
    readonly property var tiles: [
        { key: "connectivity", w: 2, h: 2,
          show: cfg("showConnectivity") && (!!backends.network || !!backends.bluetooth
                || (!!backends.kdeconnect && cfg("showAirDrop"))) },
        { key: "nowPlaying", w: 2, h: 2, show: cfg("showNowPlaying") && !!backends.media },
        { key: "focus",      w: 2, h: 1, show: cfg("showFocus") && !!backends.focus },
        { key: "stage",      w: 1, h: 1, show: cfg("showStageManager") && !!backends.desktop },
        { key: "mirror",     w: 1, h: 1, show: cfg("showScreenMirroring") && !!backends.desktop },
        { key: "display",    w: 4, h: 1, show: cfg("showDisplay") && !!backends.display },
        { key: "sound",      w: 4, h: 1, show: cfg("showSound") && !!backends.sound }
    ]

    // { rows, cells: { key: { col, row, index } } }
    readonly property var placement: {
        const taken = [];
        const isFree = (r, c, w, h) => {
            for (let y = r; y < r + h; ++y)
                for (let x = c; x < c + w; ++x)
                    if (taken[y] && taken[y][x]) return false;
            return true;
        };
        const cells = {};
        let rows = 0;
        let index = 0;
        for (const t of tiles) {
            if (!t.show) continue;
            let placed = false;
            for (let r = 0; !placed; ++r) {
                for (let c = 0; c + t.w <= Tokens.columns && !placed; ++c) {
                    if (!isFree(r, c, t.w, t.h)) continue;
                    for (let y = r; y < r + t.h; ++y) {
                        taken[y] = taken[y] || [];
                        for (let x = c; x < c + t.w; ++x) taken[y][x] = true;
                    }
                    cells[t.key] = { col: c, row: r, index: index++ };
                    rows = Math.max(rows, r + t.h);
                    placed = true;
                }
            }
        }
        return { rows: rows, cells: cells };
    }

    // Keep enough height for detail pages even when only a few tiles are shown.
    Binding { target: Tokens; property: "rows"; value: Math.max(grid.placement.rows, 4) }

    implicitWidth: Tokens.popupWidth
    implicitHeight: Tokens.popupHeight

    function reveal() {
        for (const t of [connectivity, nowPlaying, focusTile, stage, mirror, display, sound]) {
            if (t.visible) t.reveal();
        }
    }

    // Positions a tile from its placement cell; hides it when it is not placed.
    component Placed: QtObject {
        required property Item tile
        required property string key
        readonly property var cell: grid.placement.cells[key]
        property Binding bindX: Binding { target: tile; property: "x"; value: cell ? Tokens.pos(cell.col) : 0 }
        property Binding bindY: Binding { target: tile; property: "y"; value: cell ? Tokens.pos(cell.row) : 0 }
        property Binding bindVisible: Binding { target: tile; property: "visible"; value: !!cell }
        property Binding bindIndex: Binding { target: tile; property: "revealIndex"; value: cell ? cell.index : 0 }
    }

    ConnectivityTile {
        id: connectivity
        width: Tokens.span(2); height: Tokens.span(2)
        network: grid.backends.network
        bluetooth: grid.backends.bluetooth
        kdeconnect: grid.cfg("showAirDrop") ? grid.backends.kdeconnect : null
        onOpenPage: name => grid.openPage(name)
    }
    Placed { tile: connectivity; key: "connectivity" }

    NowPlayingTile {
        id: nowPlaying
        width: Tokens.span(2); height: Tokens.span(2)
        media: grid.backends.media
        onOpenPage: name => grid.openPage(name)
    }
    Placed { tile: nowPlaying; key: "nowPlaying" }

    FocusTile {
        id: focusTile
        width: Tokens.span(2); height: Tokens.span(1)
        focusBackend: grid.backends.focus
        onOpenPage: name => grid.openPage(name)
    }
    Placed { tile: focusTile; key: "focus" }

    IconTile {
        id: stage
        width: Tokens.span(1); height: Tokens.span(1)
        iconName: "window-duplicate-symbolic"
        title: i18n("Stage Manager")
        onClicked: {
            // Close the popup first so the effect is not covered by it.
            grid.closeRequested();
            grid.backends.desktop.overview();
        }
    }
    Placed { tile: stage; key: "stage" }

    IconTile {
        id: mirror
        width: Tokens.span(1); height: Tokens.span(1)
        iconName: "preferences-desktop-display-randr-symbolic"
        title: i18n("Screen Mirroring")
        onClicked: {
            grid.closeRequested();
            grid.backends.desktop.screenMirroring();
        }
    }
    Placed { tile: mirror; key: "mirror" }

    SliderTile {
        id: display
        width: Tokens.span(4); height: Tokens.span(1)
        title: i18n("Display")
        iconName: "brightness-high-symbolic"
        pageName: grid.backends.display ? "display" : ""
        enabled: !!grid.backends.display && grid.backends.display.available
        value: grid.backends.display ? grid.backends.display.brightness : 0
        onMoved: v => grid.backends.display.setBrightness(v)
        onOpenPage: name => grid.openPage(name)
    }
    Placed { tile: display; key: "display" }

    SliderTile {
        id: sound
        readonly property QtObject b: grid.backends.sound
        width: Tokens.span(4); height: Tokens.span(1)
        title: i18n("Sound")
        iconName: !b || b.muted || b.volume <= 0 ? "audio-volume-muted-symbolic"
                : b.volume < 34 ? "audio-volume-low-symbolic"
                : b.volume < 67 ? "audio-volume-medium-symbolic"
                : "audio-volume-high-symbolic"
        pageName: b ? "sound" : ""
        enabled: !!b && b.available
        value: !b || b.muted ? 0 : b.volume
        onMoved: v => b.setVolume(v)
        onOpenPage: name => grid.openPage(name)
    }
    Placed { tile: sound; key: "sound" }
}
