import QtQuick

// Mock Wi-Fi backend. Interface: available, enabled, connected, ssid, networks, toggle()
QtObject {
    property bool available: true
    property bool enabled: true
    readonly property bool connected: enabled
    readonly property string ssid: enabled ? "Rumah-5G" : ""
    readonly property var networks: enabled ? [
        { iconName: "network-wireless-symbolic", title: "Rumah-5G", subtitle: i18n("Connected"), active: true },
        { iconName: "network-wireless-symbolic", title: "Kantor-Guest", subtitle: i18n("Secured"), active: false },
        { iconName: "network-wireless-symbolic", title: "Kopi Senja", subtitle: i18n("Open"), active: false },
        { iconName: "network-wireless-symbolic", title: "AndroidAP-21", subtitle: i18n("Secured"), active: false },
        { iconName: "network-wireless-symbolic", title: "Tetangga", subtitle: i18n("Secured"), active: false }
    ] : []
    function toggle() { enabled = !enabled }
}
