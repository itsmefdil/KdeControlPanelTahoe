import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// 4×1 module: title (opens detail) + thick slider.
GlassTile {
    id: tile

    property string title
    property string iconName
    property real value: 0
    property string pageName: ""

    signal moved(real value)
    signal openPage(string name)

    accessibleName: title
    onDetailRequested: if (pageName) openPage(pageName)

    Item {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.px(9)
        anchors.leftMargin: Tokens.tileInset
        anchors.rightMargin: Tokens.tileInset
        height: Tokens.px(18)

        PC3.Label {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: tile.title
            color: Tokens.textColor
            font.pixelSize: Tokens.titleSize
            font.weight: Font.DemiBold
        }

        Kirigami.Icon {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: Tokens.px(14)
            height: width
            source: Icons.src("chevron-right")
            isMask: true
            color: Tokens.textSecondary
            visible: tile.pageName.length > 0
            opacity: headerMouse.containsMouse ? 1 : 0.6
            Behavior on opacity { NumberAnimation { duration: Tokens.fast } }
        }

        MouseArea {
            id: headerMouse
            anchors.fill: parent
            enabled: tile.pageName.length > 0
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.openPage(tile.pageName)
        }
    }

    TahoeSlider {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: Tokens.tileInset
        anchors.rightMargin: Tokens.tileInset
        anchors.bottomMargin: Tokens.px(10)
        iconName: tile.iconName
        accessibleName: tile.title
        value: tile.value
        onMoved: tile.moved(value)
        onAccepted: if (tile.pageName) tile.openPage(tile.pageName)
    }
}
