import QtQuick
import org.kde.plasma.components as PC3
import "../theme"

// Full-width text button at the bottom of a page ("Sound Settings…").
Item {
    id: control

    property string text

    signal clicked()

    implicitHeight: Tokens.px(32)

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: control.clicked()

    activeFocusOnTab: true
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            control.clicked();
            event.accepted = true;
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radiusRow
        color: Tokens.toggleOff
        opacity: mouse.containsMouse || control.activeFocus ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Tokens.fast } }
    }

    PC3.Label {
        anchors.left: parent.left
        anchors.leftMargin: Tokens.spacing
        anchors.verticalCenter: parent.verticalCenter
        text: control.text
        color: Tokens.textColor
        font.pixelSize: Tokens.titleSize
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: control.clicked()
    }
}
