import QtQuick
import org.kde.plasma.components as PC3
import "../theme"

// Toggle circle + title + subtitle. Circle toggles, the text opens the detail page.
Item {
    id: row

    property alias checked: circle.checked
    property alias iconName: circle.iconName
    property string title
    property string subtitle

    signal toggled()
    signal detailRequested()

    implicitHeight: Tokens.toggleSize
    implicitWidth: circle.width + Tokens.spacing + texts.implicitWidth

    ToggleCircle {
        id: circle
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        accessibleName: row.title
        detailOnReturn: true
        onClicked: row.toggled()
        onDetailRequested: row.detailRequested()
    }

    Column {
        id: texts
        anchors.left: circle.right
        anchors.leftMargin: Tokens.spacing
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        PC3.Label {
            width: parent.width
            text: row.title
            color: Tokens.textColor
            font.pixelSize: Tokens.titleSize
            font.weight: Font.DemiBold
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
        anchors.fill: texts
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: row.detailRequested()
    }
}
