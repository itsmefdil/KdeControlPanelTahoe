import QtQuick
import org.kde.kirigami as Kirigami

// Panel icon: two capsule toggles (macOS Control Center glyph), drawn in QML so it
// always follows the panel's text color and stays crisp at any size.
MouseArea {
    id: compact

    property var plasmoidItem
    property bool wasExpanded: false

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    onPressed: wasExpanded = plasmoidItem.expanded
    onClicked: plasmoidItem.expanded = !wasExpanded

    Accessible.role: Accessible.Button
    Accessible.name: i18n("Control Center")

    Item {
        id: glyph

        readonly property color ink: Kirigami.Theme.textColor
        readonly property real stroke: Math.max(1, Math.round(width / 14))

        anchors.centerIn: parent
        width: Math.round(Math.min(compact.width, compact.height) * 0.72)
        height: width
        scale: compact.pressed ? 0.9 : 1
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

        Repeater {
            model: [{ y: 0.10, knobRight: true }, { y: 0.56, knobRight: false }]

            Rectangle {
                required property var modelData
                width: glyph.width
                height: Math.round(glyph.height * 0.34)
                y: Math.round(glyph.height * modelData.y)
                radius: height / 2
                color: "transparent"
                border.width: glyph.stroke
                border.color: glyph.ink

                Rectangle {
                    readonly property real inset: glyph.stroke + Math.max(1, Math.round(parent.height * 0.12))
                    width: parent.height - inset * 2
                    height: width
                    radius: width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    x: parent.modelData.knobRight ? parent.width - width - inset : inset
                    color: glyph.ink
                }
            }
        }
    }
}
