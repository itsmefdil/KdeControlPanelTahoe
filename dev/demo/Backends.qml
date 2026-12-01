import QtQuick

// Demo backends with neutral, made-up data — used only for README screenshots.
// scripts/screenshot.sh --demo copies this file over the *installed* copy of
// backends/Backends.qml; it is never part of the package.
// Each object implements the same interface as the matching real backend.
QtObject {
    readonly property QtObject network: QtObject {
        readonly property bool available: true
        property bool enabled: true
        readonly property bool connected: enabled
        readonly property string ssid: "Home Network"
        readonly property bool scanning: false
        readonly property var networks: ListModel {
            ListElement { ItemUniqueName: "a"; Name: "Home Network"; ConnectionState: 2; ConnectionIcon: "network-wireless-100-locked"; Uuid: "1"; SecurityType: 6 }
            ListElement { ItemUniqueName: "b"; Name: "Home Network 5G"; ConnectionState: 4; ConnectionIcon: "network-wireless-80-locked"; Uuid: "2"; SecurityType: 6 }
            ListElement { ItemUniqueName: "c"; Name: "Corner Café"; ConnectionState: 4; ConnectionIcon: "network-wireless-60"; Uuid: ""; SecurityType: 1 }
            ListElement { ItemUniqueName: "d"; Name: "Studio Guest"; ConnectionState: 4; ConnectionIcon: "network-wireless-40-locked"; Uuid: ""; SecurityType: 6 }
        }
        function toggle() { enabled = !enabled }
        function scan() {}
        function isActive(item) { return item.ConnectionState === 2 }
        function isActivating(item) { return item.ConnectionState === 1 }
        function needsPassword(item) { return false }
        function minPasswordLength(item) { return 8 }
        function activate(item, password) {}
        function disconnect(item) {}
        function openSettings() {}
    }

    readonly property QtObject bluetooth: QtObject {
        readonly property bool available: true
        property bool enabled: true
        readonly property string connectedDevice: "Wireless Headphones"
        readonly property var devices: ListModel {
            ListElement { Name: "Wireless Headphones"; Ubi: "1"; Icon: "audio-headphones"; Paired: true; Connected: true; Connecting: false; Disconnecting: false; ConnectionFailed: false }
            ListElement { Name: "Keyboard"; Ubi: "2"; Icon: "input-keyboard"; Paired: true; Connected: false; Connecting: false; Disconnecting: false; ConnectionFailed: false }
            ListElement { Name: "Mouse"; Ubi: "3"; Icon: "input-mouse"; Paired: true; Connected: false; Connecting: false; Disconnecting: false; ConnectionFailed: false }
        }
        function toggle() { enabled = !enabled }
        function toggleDevice(ubi) {}
        function pairNewDevice() {}
        function openSettings() {}
    }

    readonly property QtObject kdeconnect: QtObject {
        readonly property bool available: true
        readonly property bool toggleable: false
        readonly property bool enabled: true
        readonly property int reachableCount: 1
        readonly property var devices: ListModel {
            ListElement { name: "Phone"; deviceId: "1"; iconName: "smartphone"; status: 3 }
            ListElement { name: "Tablet"; deviceId: "2"; iconName: "tablet"; status: 1 }
        }
        function isReachable(status) { return (status & 2) !== 0 }
        function sendFiles(id) {}
        function ring(id) {}
        function openSettings() {}
    }

    readonly property QtObject media: QtObject {
        readonly property bool hasPlayer: true
        property bool playing: true
        readonly property string title: "Golden Hour Drive"
        readonly property string artist: "The Demo Band"
        readonly property string album: "Sample Sessions"
        readonly property string artUrl: Qt.resolvedUrl("cover.png")
        readonly property string identity: "Elisa"
        readonly property string appIcon: "elisa"
        readonly property bool canGoNext: true
        readonly property bool canGoPrevious: true
        readonly property bool canSeek: true
        readonly property bool canRaise: true
        readonly property real length: 214000000
        readonly property real position: 83000000
        readonly property QtObject player: null
        readonly property var players: ListModel {}
        function playPause() { playing = !playing }
        function next() {}
        function previous() {}
        function seek(us) {}
        function updatePosition() {}
        function selectPlayer(row) {}
        function raise() {}
    }

    readonly property QtObject focus: QtObject {
        property bool enabled: false
        readonly property string subtitle: enabled ? "Do Not Disturb" : "Off"
        readonly property bool canEnableUntilEvening: true
        function toggle() { enabled = !enabled }
        function enableFor(m) {}
        function enableUntilEvening() {}
        function enableUntilTomorrow() {}
        function enableIndefinitely() {}
        function disable() {}
        function openSettings() {}
    }

    readonly property QtObject display: QtObject {
        readonly property bool available: true
        readonly property real brightness: 72
        readonly property var displays: [
            { displayName: "1", label: "Built-in Display", percent: 72, isInternal: true },
            { displayName: "2", label: "External Monitor", percent: 55, isInternal: false }
        ]
        property bool darkMode: true
        readonly property string darkScheme: "BreezeDark"
        readonly property string lightScheme: "BreezeLight"
        readonly property bool nightLightAvailable: true
        readonly property bool nightLightConfigured: true
        readonly property bool nightLight: false
        function setBrightness(v) {}
        function setDisplayBrightness(name, v) {}
        function toggleDarkMode() {}
        function toggleNightLight() {}
        function refresh() {}
        function openSettings() {}
        function openNightLightSettings() {}
    }

    readonly property QtObject sound: QtObject {
        readonly property bool available: true
        readonly property real volume: 58
        readonly property bool muted: false
        readonly property string deviceName: "Speakers"
        readonly property string sink: "speakers"
        readonly property var outputs: ListModel {
            ListElement { Description: "Speakers"; IconName: "audio-speakers"; FormFactor: ""; PulseObject: "speakers" }
            ListElement { Description: "Wireless Headphones"; IconName: "audio-headphones"; FormFactor: "headphone"; PulseObject: "headphones" }
        }
        readonly property var streams: ListModel {}
        function toPercent(raw) { return raw }
        function setVolume(v) {}
        function toggleMute() {}
        function setDefaultOutput(o) {}
        function setStreamVolume(s, v) {}
        function openSettings() {}
    }

    readonly property QtObject desktop: QtObject {
        property string overviewShortcut: "Overview"
        function overview() {}
        function screenMirroring() {}
    }
}
