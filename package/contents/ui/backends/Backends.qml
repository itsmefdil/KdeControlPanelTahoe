import QtQuick
import "../mock"

// Single place where backends are created and shared by tiles and pages.
// M0: everything is mocked. Each milestone swaps one mock for a real backend
// with the same interface (see the comment at the top of each Mock*.qml).
QtObject {
    readonly property QtObject network: MockNetwork {}
    readonly property QtObject bluetooth: MockBluetooth {}
    readonly property QtObject kdeconnect: MockKdeConnect {}
    readonly property QtObject media: MockMedia {}
    readonly property QtObject focus: MockFocus {}
    readonly property QtObject display: MockDisplay {}
    readonly property QtObject sound: MockSound {}
    readonly property QtObject desktop: MockDesktop {}
}
