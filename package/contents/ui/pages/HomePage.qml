import QtQuick
import "../tiles"
import "../theme"

// The tile grid. Tiles are placed with exact grid math (Tokens.pos / Tokens.span)
// instead of a Layout so every edge lines up to the pixel.
//
//   col:   0     1     2     3
//   row 0 [ Connectivity ][ Now Playing ]
//   row 1 [   (2×2)      ][   (2×2)     ]
//   row 2 [ Focus (2×1)  ][Stage][Mirror]
//   row 3 [ Display (4×1)               ]
//   row 4 [ Sound   (4×1)               ]
Item {
    id: grid

    property QtObject backends

    signal openPage(string name)

    implicitWidth: Tokens.popupWidth
    implicitHeight: Tokens.popupHeight

    function reveal() {
        for (const t of [connectivity, nowPlaying, focusTile, stage, mirror, display, sound]) {
            t.reveal();
        }
    }

    ConnectivityTile {
        id: connectivity
        x: Tokens.pos(0); y: Tokens.pos(0)
        width: Tokens.span(2); height: Tokens.span(2)
        revealIndex: 0
        network: grid.backends.network
        bluetooth: grid.backends.bluetooth
        kdeconnect: grid.backends.kdeconnect
        onOpenPage: name => grid.openPage(name)
    }

    NowPlayingTile {
        id: nowPlaying
        x: Tokens.pos(2); y: Tokens.pos(0)
        width: Tokens.span(2); height: Tokens.span(2)
        revealIndex: 1
        media: grid.backends.media
        onOpenPage: name => grid.openPage(name)
    }

    FocusTile {
        id: focusTile
        x: Tokens.pos(0); y: Tokens.pos(2)
        width: Tokens.span(2); height: Tokens.span(1)
        revealIndex: 2
        focusBackend: grid.backends.focus
        onOpenPage: name => grid.openPage(name)
    }

    IconTile {
        id: stage
        x: Tokens.pos(2); y: Tokens.pos(2)
        width: Tokens.span(1); height: Tokens.span(1)
        revealIndex: 3
        iconName: "window-duplicate-symbolic"
        title: i18n("Stage Manager")
        onClicked: grid.backends.desktop.overview()
    }

    IconTile {
        id: mirror
        x: Tokens.pos(3); y: Tokens.pos(2)
        width: Tokens.span(1); height: Tokens.span(1)
        revealIndex: 4
        iconName: "preferences-desktop-display-randr-symbolic"
        title: i18n("Screen Mirroring")
        onClicked: grid.backends.desktop.screenMirroring()
    }

    SliderTile {
        id: display
        x: Tokens.pos(0); y: Tokens.pos(3)
        width: Tokens.span(4); height: Tokens.span(1)
        revealIndex: 5
        title: i18n("Display")
        iconName: "brightness-high-symbolic"
        pageName: grid.backends.display ? "display" : ""
        enabled: !!grid.backends.display && grid.backends.display.available
        value: grid.backends.display ? grid.backends.display.brightness : 0
        onMoved: v => grid.backends.display.setBrightness(v)
        onOpenPage: name => grid.openPage(name)
    }

    SliderTile {
        id: sound
        readonly property QtObject b: grid.backends.sound
        x: Tokens.pos(0); y: Tokens.pos(4)
        width: Tokens.span(4); height: Tokens.span(1)
        revealIndex: 6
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
}
