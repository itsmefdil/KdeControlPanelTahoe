import QtQuick
import "../mock"

// Single place where backends are created and shared by tiles and pages.
//
// System backends are created at runtime with Qt.createComponent so that a missing
// optional package (plasma-nm, bluedevil, kdeconnect …) only hides the matching tile
// instead of breaking the whole plasmoid. A missing backend is `null`; tiles and
// pages must check for that.
//
// Real: media, focus (M3), network, bluetooth, kdeconnect (M2), display, sound (M1).
// Mocked: desktop.
QtObject {
    id: backends

    property QtObject network: null
    property QtObject bluetooth: null
    property QtObject kdeconnect: null
    property QtObject display: null
    property QtObject sound: null

    property QtObject media: null
    property QtObject focus: null
    readonly property QtObject desktop: MockDesktop {}

    function load(file) {
        const component = Qt.createComponent(Qt.resolvedUrl(file));
        if (component.status !== Component.Ready) {
            console.warn("KdeControlPanelTahoe: backend unavailable:", file, component.errorString());
            return null;
        }
        return component.createObject(backends);
    }

    Component.onCompleted: {
        network = load("NetworkBackend.qml");
        bluetooth = load("BluetoothBackend.qml");
        kdeconnect = load("KdeConnectBackend.qml");
        display = load("DisplayBackend.qml");
        sound = load("SoundBackend.qml");
        media = load("MediaBackend.qml");
        focus = load("FocusBackend.qml");
    }
}
