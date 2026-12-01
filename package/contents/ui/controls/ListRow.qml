import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "../theme"

// Row used in detail pages (network, device, output …).
Item {
    id: row

    property string iconName
    property string title
    property string subtitle
    property bool active: false

    signal clicked()

    implicitHeight: Tokens.listRowHeight

    Accessible.role: Accessible.ListItem
    Accessible.name: title
    Accessible.description: subtitle
    Accessible.onPressAction: row.clicked()

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radiusRow
        color: Tokens.toggleOff
        opacity: mouse.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Tokens.fast } }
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
            isMask: true
            color: row.active ? Tokens.iconOn : Tokens.textColor
        }
    }

    Column {
        anchors.left: badge.right
        anchors.leftMargin: Tokens.spacing
        anchors.right: parent.right
        anchors.rightMargin: Tokens.spacing
        anchors.verticalCenter: parent.verticalCenter

        PC3.Label {
            width: parent.width
            text: row.title
            color: Tokens.textColor
            font.pixelSize: Tokens.titleSize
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
}
