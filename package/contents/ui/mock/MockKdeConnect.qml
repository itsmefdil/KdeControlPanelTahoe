import QtQuick

// Mock KDE Connect backend (shown as "AirDrop"). Interface: available, enabled, devices, toggle()
QtObject {
    property bool available: true
    property bool enabled: true
    readonly property var devices: [
        { iconName: "smartphone-symbolic", title: "Pixel 8", subtitle: i18n("Reachable"), active: true },
        { iconName: "computer-laptop-symbolic", title: "ThinkPad", subtitle: i18n("Not reachable"), active: false }
    ]
    function toggle() { enabled = !enabled }
}
