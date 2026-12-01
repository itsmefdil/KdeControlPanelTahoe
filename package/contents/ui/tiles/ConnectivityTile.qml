import QtQuick
import "../controls"
import "../theme"

// 2×2 module: Wi-Fi, Bluetooth, AirDrop (KDE Connect).
GlassTile {
    id: tile

    property QtObject network
    property QtObject bluetooth
    property QtObject kdeconnect

    signal openPage(string name)

    accessibleName: i18n("Connectivity")

    Column {
        id: rows

        readonly property int count: (wifiRow.visible ? 1 : 0) + (btRow.visible ? 1 : 0) + (airdropRow.visible ? 1 : 0)
        readonly property int free: tile.height - 2 * Tokens.tileInset - count * Tokens.toggleSize

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Tokens.tileInset
        anchors.rightMargin: Tokens.tileInset
        anchors.verticalCenter: parent.verticalCenter
        // Spread rows over the tile, but keep them grouped when there are fewer rows.
        spacing: count > 1 ? Math.min(free / (count - 1), Tokens.px(16)) : 0

        ToggleRow {
            id: wifiRow
            width: parent.width
            visible: tile.network && tile.network.available
            iconName: "network-wireless-symbolic"
            title: i18n("Wi-Fi")
            subtitle: !tile.network ? ""
                    : !tile.network.enabled ? i18n("Off")
                    : tile.network.connected ? tile.network.ssid
                    : i18n("Not Connected")
            checked: !!tile.network && tile.network.enabled
            onToggled: tile.network.toggle()
            onDetailRequested: tile.openPage("wifi")
        }

        ToggleRow {
            id: btRow
            width: parent.width
            visible: tile.bluetooth && tile.bluetooth.available
            iconName: "network-bluetooth-symbolic"
            title: i18n("Bluetooth")
            subtitle: !tile.bluetooth ? ""
                    : !tile.bluetooth.enabled ? i18n("Off")
                    : tile.bluetooth.connectedDevice.length > 0 ? tile.bluetooth.connectedDevice
                    : i18n("On")
            checked: !!tile.bluetooth && tile.bluetooth.enabled
            onToggled: tile.bluetooth.toggle()
            onDetailRequested: tile.openPage("bluetooth")
        }

        ToggleRow {
            id: airdropRow
            width: parent.width
            visible: tile.kdeconnect && tile.kdeconnect.available
            iconName: "kdeconnect-symbolic"
            title: i18n("AirDrop")
            subtitle: !tile.kdeconnect ? ""
                    : tile.kdeconnect.reachableCount > 0
                      ? i18np("%1 device nearby", "%1 devices nearby", tile.kdeconnect.reachableCount)
                      : i18n("No devices")
            checked: !!tile.kdeconnect && tile.kdeconnect.enabled
            // KDE Connect has no global switch: the circle opens the device list.
            onToggled: tile.kdeconnect.toggleable ? tile.kdeconnect.toggle() : tile.openPage("airdrop")
            onDetailRequested: tile.openPage("airdrop")
        }
    }
}
