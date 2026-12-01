import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "../theme"

// Row used in detail pages (network, device, output …).
// Optional: a busy spinner while connecting, and trailing items (buttons) on the right.
Item {
    id: row

    property string iconName
    property string fallbackIcon: "question-symbolic"
    property string title
    property string subtitle
    property bool active: false
    property bool busy: false
    property bool emphasized: active
    default property alias trailing: trailingRow.data

    signal clicked()

    implicitHeight: Tokens.listRowHeight

    Accessible.role: Accessible.ListItem
    Accessible.name: title
    Accessible.description: subtitle
    Accessible.onPressAction: row.clicked()

    activeFocusOnTab: visible
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            row.clicked();
            event.accepted = true;
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radiusRow
        color: Tokens.toggleOff
        opacity: mouse.containsMouse || row.activeFocus ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Tokens.fast } }
    }

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radiusRow
        color: "transparent"
        border.width: 2
        border.color: Tokens.focusRing
        visible: row.activeFocus
    }

    Rectangle {
        id: badge
        anchors.left: parent.left
        anchors.leftMargin: Tokens.spacingSmall
        anchors.verticalCenter: parent.verticalCenter
        width: Tokens.px(28)
        height: width
        radius: width / 2
        color: row.active ? Tokens.accentColor : Tokens.toggleOff
        Behavior on color { ColorAnimation { duration: Tokens.normal } }

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.round(parent.width * 0.55)
            height: width
            source: row.iconName
            fallback: row.fallbackIcon
            isMask: true
            color: row.active ? Tokens.iconOn : Tokens.textColor
        }
    }

    Column {
        anchors.left: badge.right
        anchors.leftMargin: Tokens.spacing
        anchors.right: trailingRow.left
        anchors.rightMargin: Tokens.spacing
        anchors.verticalCenter: parent.verticalCenter

        PC3.Label {
            width: parent.width
            text: row.title
            color: Tokens.textColor
            font.pixelSize: Tokens.titleSize
            font.weight: row.emphasized ? Font.DemiBold : Font.Normal
            elide: Text.ElideRight
        }
        PC3.Label {
            width: parent.width
            text: row.subtitle
            visible: text.length > 0
            color: Tokens.textSecondary
            font.pixelSize: Tokens.subtitleSize
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: row.clicked()
    }

    // Above the row MouseArea so trailing buttons get their own clicks.
    Row {
        id: trailingRow
        anchors.right: parent.right
        anchors.rightMargin: Tokens.spacingSmall
        anchors.verticalCenter: parent.verticalCenter
        spacing: Tokens.spacingSmall

        PC3.BusyIndicator {
            anchors.verticalCenter: parent.verticalCenter
            width: Tokens.px(20)
            height: width
            visible: row.busy
            running: visible
        }
    }
}
