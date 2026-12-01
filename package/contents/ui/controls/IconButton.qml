import QtQuick
import org.kde.kirigami as Kirigami
import "../theme"

// Flat round icon button (media controls, back button, chevrons).
Item {
    id: control

    property string iconName
    property int size: Tokens.toggleSize
    property real iconRatio: 0.55
    property color iconColor: Tokens.textColor
    property string accessibleName: ""

    signal clicked()

    implicitWidth: size
    implicitHeight: size
    opacity: enabled ? 1 : 0.35
    Behavior on opacity { NumberAnimation { duration: Tokens.fast } }

    Accessible.role: Accessible.Button
    Accessible.name: accessibleName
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
        radius: width / 2
        color: Tokens.toggleOff
        opacity: mouse.containsMouse || control.activeFocus ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Tokens.fast } }
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Math.round(control.size * control.iconRatio)
        height: width
        source: Icons.src(control.iconName)
        isMask: true
        color: control.iconColor
        scale: mouse.pressed ? 0.85 : 1
        Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: control.clicked()
    }
}
