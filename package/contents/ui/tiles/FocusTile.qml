import QtQuick
import "../controls"
import "../theme"

// 2×1 module: Focus (Do Not Disturb).
GlassTile {
    id: tile

    property QtObject focusBackend

    signal openPage(string name)

    readonly property bool on: !!focusBackend && focusBackend.enabled

    interactive: true
    accessibleName: i18n("Focus")
    onClicked: openPage("focus")
    onDetailRequested: openPage("focus")

    ToggleRow {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Tokens.tileInset
        anchors.rightMargin: Tokens.tileInset
        anchors.verticalCenter: parent.verticalCenter
        iconName: "weather-clear-night-symbolic"
        title: i18n("Focus")
        subtitle: tile.focusBackend ? tile.focusBackend.subtitle : ""
        checked: tile.on
        onToggled: if (tile.focusBackend) tile.focusBackend.toggle()
        onDetailRequested: tile.openPage("focus")
    }
}
