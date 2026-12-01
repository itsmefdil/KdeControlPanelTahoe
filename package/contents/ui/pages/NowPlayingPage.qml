import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// Now Playing detail: artwork, track info, seek bar, transport, player picker.
PageFrame {
    id: page

    property QtObject backend

    readonly property bool hasPlayer: backend.hasPlayer

    title: i18n("Now Playing")
    footerText: backend.canRaise ? i18n("Open %1", backend.identity) : ""
    onFooterClicked: backend.raise()

    function formatTime(microseconds) {
        const total = Math.max(0, Math.floor(microseconds / 1000000));
        const h = Math.floor(total / 3600);
        const m = Math.floor((total % 3600) / 60);
        const s = String(total % 60).padStart(2, "0");
        return h > 0 ? h + ":" + String(m).padStart(2, "0") + ":" + s : m + ":" + s;
    }

    Timer {
        interval: 1000
        repeat: true
        running: page.backend.playing
        triggeredOnStart: true
        onTriggered: page.backend.updatePosition()
    }

    // ── Track ─────────────────────────────────────────────────────────────
    Item {
        width: page.contentWidth
        height: Tokens.px(72)
        visible: page.hasPlayer

        Item {
            id: art
            anchors.left: parent.left
            anchors.leftMargin: Tokens.spacingSmall
            anchors.verticalCenter: parent.verticalCenter
            width: Tokens.px(64)
            height: width

            Kirigami.ShadowedRectangle {
                anchors.fill: parent
                radius: Tokens.radiusRow
                color: Tokens.toggleOff
                visible: cover.status !== Image.Ready

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Math.round(parent.width * 0.45)
                    height: width
                    source: "folder-music-symbolic"
                    isMask: true
                    color: Tokens.textSecondary
                }
            }

            Kirigami.ShadowedImage {
                id: cover
                anchors.fill: parent
                radius: Tokens.radiusRow
                source: page.backend.artUrl
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(width * 2, height * 2)
                asynchronous: true
                visible: status === Image.Ready
                shadow.size: Tokens.px(8)
                shadow.color: Tokens.tileShadow
            }
        }

        Column {
            anchors.left: art.right
            anchors.leftMargin: Tokens.spacing
            anchors.right: parent.right
            anchors.verticalCenter: art.verticalCenter

            PC3.Label {
                width: parent.width
                text: page.backend.title
                color: Tokens.textColor
                font.pixelSize: Tokens.titleSize
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            PC3.Label {
                width: parent.width
                text: page.backend.artist
                visible: text.length > 0
                color: Tokens.textSecondary
                font.pixelSize: Tokens.subtitleSize
                elide: Text.ElideRight
            }
            PC3.Label {
                width: parent.width
                text: page.backend.album
                visible: text.length > 0 && text !== page.backend.artist
                color: Tokens.textSecondary
                font.pixelSize: Tokens.subtitleSize
                elide: Text.ElideRight
            }
        }
    }

    // ── Seek bar ──────────────────────────────────────────────────────────
    Column {
        width: page.contentWidth
        visible: page.hasPlayer && page.backend.length > 0
        topPadding: Tokens.spacingSmall
        spacing: Tokens.px(2)

        TahoeSlider {
            id: seek
            width: parent.width
            trackHeight: Tokens.px(10)
            enabled: page.backend.canSeek
            from: 0
            to: Math.max(1, page.backend.length)
            stepSize: 0
            wheelStep: 5000000   // 5 s
            accessibleName: i18n("Position")
            value: page.backend.position
            onMoved: page.backend.seek(value)
        }

        Item {
            width: parent.width
            height: elapsed.implicitHeight

            PC3.Label {
                id: elapsed
                anchors.left: parent.left
                text: page.formatTime(seek.pressed ? seek.value : page.backend.position)
                color: Tokens.textSecondary
                font.pixelSize: Tokens.subtitleSize
                font.features: { "tnum": 1 }
            }
            PC3.Label {
                anchors.right: parent.right
                text: "-" + page.formatTime(page.backend.length - (seek.pressed ? seek.value : page.backend.position))
                color: Tokens.textSecondary
                font.pixelSize: Tokens.subtitleSize
                font.features: { "tnum": 1 }
            }
        }
    }

    // ── Transport ─────────────────────────────────────────────────────────
    Item {
        width: page.contentWidth
        height: Tokens.px(52)
        visible: page.hasPlayer

        Row {
            anchors.centerIn: parent
            spacing: Tokens.px(16)

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "media-skip-backward-symbolic"
                enabled: page.backend.canGoPrevious
                accessibleName: i18n("Previous track")
                onClicked: page.backend.previous()
            }
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                size: Tokens.px(48)
                iconName: page.backend.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
                accessibleName: page.backend.playing ? i18n("Pause") : i18n("Play")
                onClicked: page.backend.playPause()
            }
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "media-skip-forward-symbolic"
                enabled: page.backend.canGoNext
                accessibleName: i18n("Next track")
                onClicked: page.backend.next()
            }
        }
    }

    // ── Player picker (only when there is a choice) ───────────────────────
    SectionLabel {
        width: page.contentWidth
        text: i18n("Players")
        visible: playerList.realPlayers > 1
    }

    Repeater {
        id: playerList
        // Row 0 is the automatic "multiplexer" entry; count only real players.
        readonly property int realPlayers: Math.max(0, count - 1)
        model: page.backend.players

        delegate: ListRow {
            required property var model
            required property int index
            visible: !model.isMultiplexer && playerList.realPlayers > 1
            width: page.contentWidth
            iconName: model.desktopEntry || model.iconName
            fallbackIcon: "folder-music-symbolic"
            title: model.identity
            subtitle: model.track || ""
            active: model.container === page.backend.player
            onClicked: page.backend.selectPlayer(index)
        }
    }

    // ── Nothing playing ───────────────────────────────────────────────────
    Column {
        width: page.contentWidth
        visible: !page.hasPlayer
        topPadding: Tokens.px(60)
        spacing: Tokens.spacing

        Kirigami.Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Tokens.px(40)
            height: width
            source: "folder-music-symbolic"
            isMask: true
            color: Tokens.textSecondary
        }
        PC3.Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: i18n("Not Playing")
            color: Tokens.textSecondary
            font.pixelSize: Tokens.titleSize
        }
    }
}
