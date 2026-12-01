import QtQuick

// Mock volume backend. Interface: volume (0-100), muted, outputs, setVolume(v), toggleMute()
QtObject {
    property real volume: 45
    property bool muted: false
    readonly property var outputs: [
        { iconName: "audio-speakers-symbolic", title: i18n("Built-in Speakers"), subtitle: "", active: true },
        { iconName: "audio-headphones-symbolic", title: "AirPods Pro", subtitle: i18n("Bluetooth"), active: false },
        { iconName: "monitor-symbolic", title: "HDMI — LG UltraFine", subtitle: "", active: false }
    ]
    function setVolume(v) { volume = v; if (v > 0) muted = false }
    function toggleMute() { muted = !muted }
}
