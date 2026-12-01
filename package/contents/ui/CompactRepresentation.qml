import QtQuick
import org.kde.kirigami as Kirigami

// Panel icon: macOS Control Center glyph (two toggles). The SVG is monochrome and
// recolored with the panel's text color, so it works on light, dark and
// transparent panels. The knob on the bottom toggle is a real cut-out.
MouseArea {
    id: compact

    property var plasmoidItem
    property bool wasExpanded: false
    // Fraction of the available square the glyph occupies (config: panelIconSize).
    property real iconScale: 0.65

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    onPressed: wasExpanded = plasmoidItem.expanded
    onClicked: plasmoidItem.expanded = !wasExpanded

    Accessible.role: Accessible.Button
    Accessible.name: i18n("Control Center")

    Kirigami.Icon {
        anchors.centerIn: parent
        // Even pixel size keeps the 24px-grid SVG as crisp as possible.
        width: Math.max(8, 2 * Math.round(Math.min(compact.width, compact.height) * compact.iconScale / 2))
        height: width
        source: Qt.resolvedUrl("../icons/control-center-symbolic.svg")
        isMask: true
        color: Kirigami.Theme.textColor
        active: compact.containsMouse || compact.plasmoidItem.expanded
        scale: compact.pressed ? 0.9 : 1
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    }
}
