import QtQuick
import org.kde.kirigami as Kirigami
import "../theme"

// Round on/off button (Wi-Fi, Bluetooth, Focus …). Color cross-fades between states.
Item {
    id: control

    property bool checked: false
    property string iconName
    property int size: Tokens.toggleSize
    property color onColor: Tokens.accentColor
    property string accessibleName: ""
    // When true, Return/Enter emits detailRequested() instead of toggling (Space still toggles).
    property bool detailOnReturn: false

    signal clicked()
    signal detailRequested()

    implicitWidth: size
    implicitHeight: size

    Accessible.role: Accessible.CheckBox
    Accessible.name: accessibleName
    Accessible.checkable: true
    Accessible.checked: checked
    Accessible.onPressAction: control.clicked()
    Accessible.onToggleAction: control.clicked()

    activeFocusOnTab: true
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space) {
            control.clicked();
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            control.detailOnReturn ? control.detailRequested() : control.clicked();
            event.accepted = true;
        }
    }

    Rectangle {
        id: circle
        anchors.centerIn: parent
        width: control.size
        height: control.size
        radius: width / 2
        color: control.checked ? control.onColor
             : mouse.containsMouse ? Tokens.toggleOffHover
             : Tokens.toggleOff
        scale: mouse.pressed ? 0.9 : 1
        Behavior on color { ColorAnimation { duration: Tokens.normal; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.round(control.size * 0.5)
            height: width
            source: Icons.src(control.iconName)
            isMask: true
            color: control.checked ? Tokens.iconOn : Tokens.textColor
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: control.size + 4
        height: width
        radius: width / 2
        color: "transparent"
        border.width: 2
        border.color: Tokens.focusRing
        visible: control.activeFocus
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: control.clicked()
    }
}
