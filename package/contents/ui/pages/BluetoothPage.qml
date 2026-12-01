import QtQuick
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// Bluetooth detail: on/off switch, paired devices (click = connect/disconnect).
PageFrame {
    id: page

    property QtObject backend

    title: i18n("Bluetooth")
    showSwitch: true
    checked: backend.enabled
    onToggled: backend.toggle()
    footerText: i18n("Bluetooth Settings…")
    onFooterClicked: backend.openSettings()

    function deviceIcon(icon) {
        if (!icon) {
            return "network-bluetooth-symbolic";
        }
        return icon.endsWith("-symbolic") ? icon : icon + "-symbolic";
    }

    SectionLabel {
        width: page.contentWidth
        text: i18n("My Devices")
        visible: page.backend.enabled
    }

    // Two passes over the same model: connected devices first, then the other
    // paired ones. Rows that do not match are invisible, which Column skips.
    Repeater {
        model: page.backend.enabled ? page.backend.devices : null
        delegate: DeviceRow { wantConnected: true }
    }
    Repeater {
        model: page.backend.enabled ? page.backend.devices : null
        delegate: DeviceRow { wantConnected: false }
    }

    component DeviceRow: ListRow {
        required property var model
        property bool wantConnected
        readonly property int battery: model.Battery ? model.Battery.percentage : -1

        visible: model.Paired && model.Connected === wantConnected
        width: page.contentWidth
        iconName: page.deviceIcon(model.Icon)
        fallbackIcon: "network-bluetooth-symbolic"
        title: model.Name
        subtitle: model.Connecting ? i18n("Connecting…")
                : model.Disconnecting ? i18n("Disconnecting…")
                : model.ConnectionFailed ? i18n("Connection failed")
                : model.Connected ? (battery >= 0 ? i18n("Connected · %1%", battery) : i18n("Connected"))
                : i18n("Not Connected")
        active: model.Connected
        busy: model.Connecting || model.Disconnecting
        onClicked: page.backend.toggleDevice(model.Ubi)
    }

    ListRow {
        width: page.contentWidth
        visible: page.backend.enabled
        iconName: "list-add-symbolic"
        title: i18n("Pair New Device…")
        emphasized: false
        onClicked: page.backend.pairNewDevice()
    }

    PC3.Label {
        width: page.contentWidth
        topPadding: Tokens.px(40)
        horizontalAlignment: Text.AlignHCenter
        visible: !page.backend.enabled
        text: i18n("Bluetooth is turned off")
        color: Tokens.textSecondary
        font.pixelSize: Tokens.subtitleSize
    }
}
