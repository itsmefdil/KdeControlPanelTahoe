import QtQuick
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// "AirDrop" detail backed by KDE Connect: paired devices, send files, ring a phone.
PageFrame {
    id: page

    property QtObject backend

    title: i18n("AirDrop")
    footerText: i18n("KDE Connect Settings…")
    onFooterClicked: backend.openSettings()

    PC3.Label {
        width: page.contentWidth
        leftPadding: Tokens.spacingSmall
        rightPadding: Tokens.spacingSmall
        bottomPadding: Tokens.spacingSmall
        wrapMode: Text.WordWrap
        text: i18n("Share files with your phone and other devices through KDE Connect.")
        color: Tokens.textSecondary
        font.pixelSize: Tokens.subtitleSize
    }

    Repeater {
        id: devices
        model: page.backend.devices

        delegate: ListRow {
            id: deviceRow

            required property var model
            readonly property bool reachable: page.backend.isReachable(model.status)

            width: page.contentWidth
            iconName: model.iconName
            fallbackIcon: "smartphone-symbolic"
            title: model.name
            subtitle: reachable ? i18n("Nearby") : i18n("Not reachable")
            active: reachable
            onClicked: if (reachable) page.backend.sendFiles(model.deviceId)

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: deviceRow.reachable
                size: Tokens.px(26)
                iconName: "find-location-symbolic"
                accessibleName: i18n("Ring %1", deviceRow.model.name)
                onClicked: page.backend.ring(deviceRow.model.deviceId)
            }
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: deviceRow.reachable
                size: Tokens.px(26)
                iconName: "document-send-symbolic"
                accessibleName: i18n("Send files to %1", deviceRow.model.name)
                onClicked: page.backend.sendFiles(deviceRow.model.deviceId)
            }
        }
    }

    PC3.Label {
        width: page.contentWidth
        topPadding: Tokens.px(40)
        horizontalAlignment: Text.AlignHCenter
        visible: devices.count === 0
        wrapMode: Text.WordWrap
        text: i18n("No paired devices.\nPair a device in KDE Connect settings.")
        color: Tokens.textSecondary
        font.pixelSize: Tokens.subtitleSize
    }
}
