import QtQuick

// Mock Bluetooth backend. Interface: available, enabled, connectedDevice, devices, toggle()
QtObject {
    property bool available: true
    property bool enabled: true
    readonly property string connectedDevice: enabled ? "AirPods Pro" : ""
    readonly property var devices: enabled ? [
        { iconName: "audio-headphones-symbolic", title: "AirPods Pro", subtitle: i18n("Connected · 80%"), active: true },
        { iconName: "input-keyboard-symbolic", title: "MX Keys", subtitle: i18n("Not connected"), active: false },
        { iconName: "input-mouse-symbolic", title: "MX Master 3", subtitle: i18n("Not connected"), active: false }
    ] : []
    function toggle() { enabled = !enabled }
}
