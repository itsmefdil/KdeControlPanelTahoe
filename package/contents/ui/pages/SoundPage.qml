import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// Sound detail: master volume, output device picker, per-application volume.
PageFrame {
    id: page

    property QtObject backend

    title: i18n("Sound")
    footerText: i18n("Sound Settings…")
    onFooterClicked: backend.openSettings()

    function volumeIcon(percent, muted) {
        return muted || percent <= 0 ? "audio-volume-muted-symbolic"
             : percent < 34 ? "audio-volume-low-symbolic"
             : percent < 67 ? "audio-volume-medium-symbolic"
             : "audio-volume-high-symbolic";
    }

    function outputIcon(iconName, formFactor) {
        if (iconName && iconName.length > 0) {
            return iconName.endsWith("-symbolic") ? iconName : iconName + "-symbolic";
        }
        switch (formFactor) {
        case "headset":
        case "headphone":
        case "hands-free":
            return "audio-headphones-symbolic";
        default:
            return "audio-speakers-symbolic";
        }
    }

    TahoeSlider {
        width: page.contentWidth
        iconName: page.volumeIcon(page.backend.volume, page.backend.muted)
        accessibleName: i18n("Volume")
        enabled: page.backend.available
        value: page.backend.muted ? 0 : page.backend.volume
        onMoved: page.backend.setVolume(value)
    }

    SectionLabel {
        width: page.contentWidth
        text: i18n("Output")
    }

    Repeater {
        model: page.backend.outputs

        delegate: ListRow {
            required property var model
            width: page.contentWidth
            iconName: page.outputIcon(model.IconName, model.FormFactor)
            title: model.Description
            active: model.PulseObject === page.backend.sink
            onClicked: page.backend.setDefaultOutput(model.PulseObject)
        }
    }

    SectionLabel {
        width: page.contentWidth
        text: i18n("Applications")
        visible: streams.count > 0
    }

    Repeater {
        id: streams
        model: page.backend.streams

        delegate: Item {
            id: streamRow

            required property var model
            readonly property var stream: model.PulseObject
            readonly property string appName: model.Client && model.Client.name ? model.Client.name : model.Name
            readonly property string appIcon: {
                const props = stream && stream.properties ? stream.properties : {};
                return model.IconName || props["application.icon_name"] || "folder-music-symbolic";
            }

            width: page.contentWidth
            height: Tokens.px(52)

            Kirigami.Icon {
                id: appIconItem
                anchors.left: parent.left
                anchors.leftMargin: Tokens.spacingSmall
                anchors.verticalCenter: parent.verticalCenter
                width: Tokens.px(24)
                height: width
                source: streamRow.appIcon
            }

            PC3.Label {
                id: appLabel
                anchors.top: parent.top
                anchors.topMargin: Tokens.spacingSmall
                anchors.left: appIconItem.right
                anchors.leftMargin: Tokens.spacing
                anchors.right: parent.right
                text: streamRow.appName
                color: Tokens.textColor
                font.pixelSize: Tokens.subtitleSize
                elide: Text.ElideRight
            }

            TahoeSlider {
                anchors.left: appLabel.left
                anchors.right: parent.right
                anchors.rightMargin: Tokens.spacingSmall
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Tokens.spacingSmall
                trackHeight: Tokens.px(18)
                iconName: ""
                accessibleName: i18n("%1 volume", streamRow.appName)
                value: !streamRow.stream || streamRow.stream.muted ? 0 : page.backend.toPercent(streamRow.stream.volume)
                onMoved: page.backend.setStreamVolume(streamRow.stream, value)
            }
        }
    }
}
