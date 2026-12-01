import QtQuick
import "../mock"
import "."

// Single place where backends are created and shared by tiles and pages.
// Each milestone swaps one mock for a real backend with the same interface
// (see the comment at the top of each backend / Mock*.qml).
// Real: sound, display (M1). Mocked: the rest.
QtObject {
    readonly property QtObject network: MockNetwork {}
    readonly property QtObject bluetooth: MockBluetooth {}
    readonly property QtObject kdeconnect: MockKdeConnect {}
    readonly property QtObject media: MockMedia {}
    readonly property QtObject focus: MockFocus {}
    readonly property QtObject display: DisplayBackend {}
    readonly property QtObject sound: SoundBackend {}
    readonly property QtObject desktop: MockDesktop {}
}
