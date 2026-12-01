import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// 2×2 module: artwork, title/artist, transport controls.
GlassTile {
    id: tile

    property QtObject media

    signal openPage(string name)

    readonly property bool hasPlayer: !!media && media.hasPlayer

    interactive: true
    accessibleName: i18n("Now Playing")
    onClicked: openPage("nowplaying")
    onDetailRequested: openPage("nowplaying")

    // ── With a player ─────────────────────────────────────────────────────
    Item {
        anchors.fill: parent
        anchors.margins: Tokens.tileInset
        visible: tile.hasPlayer

        Item {
            id: art
            width: Tokens.px(48)
            height: width

            Kirigami.ShadowedRectangle {
                anchors.fill: parent
                radius: Tokens.radiusRow
                color: Tokens.toggleOff
                visible: cover.status !== Image.Ready

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Math.round(parent.width * 0.5)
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
                source: tile.hasPlayer ? tile.media.artUrl : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(width * 2, height * 2)
                visible: status === Image.Ready
                asynchronous: true
            }
        }

        Column {
            anchors.left: art.right
            anchors.leftMargin: Tokens.spacing
            anchors.right: parent.right
            anchors.verticalCenter: art.verticalCenter

            PC3.Label {
                width: parent.width
                text: tile.hasPlayer ? tile.media.title : ""
                color: Tokens.textColor
                font.pixelSize: Tokens.titleSize
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            PC3.Label {
                width: parent.width
                text: tile.hasPlayer ? tile.media.artist : ""
                color: Tokens.textSecondary
                font.pixelSize: Tokens.subtitleSize
                elide: Text.ElideRight
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            spacing: Tokens.spacing

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "media-skip-backward-symbolic"
                enabled: tile.hasPlayer && tile.media.canGoPrevious
                accessibleName: i18n("Previous track")
                onClicked: tile.media.previous()
            }
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                size: Tokens.px(40)
                iconName: tile.hasPlayer && tile.media.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
                accessibleName: tile.hasPlayer && tile.media.playing ? i18n("Pause") : i18n("Play")
                onClicked: tile.media.playPause()
            }
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "media-skip-forward-symbolic"
                enabled: tile.hasPlayer && tile.media.canGoNext
                accessibleName: i18n("Next track")
                onClicked: tile.media.next()
            }
        }
    }

    // ── Nothing playing ───────────────────────────────────────────────────
    Column {
        anchors.centerIn: parent
        spacing: Tokens.spacingSmall
        visible: !tile.hasPlayer

        Kirigami.Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Tokens.px(32)
            height: width
            source: "folder-music-symbolic"
            isMask: true
            color: Tokens.textSecondary
        }
        PC3.Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: i18n("Not Playing")
            color: Tokens.textSecondary
            font.pixelSize: Tokens.subtitleSize
        }
    }
}
