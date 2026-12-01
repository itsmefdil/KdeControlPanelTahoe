import QtQuick
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// Generic detail page used in M0: header (+ optional switch) and a list read
// from the backend. Feature-specific pages replace this from M1 onwards.
Item {
    id: page

    property string title
    property QtObject backend
    property string switchProp: ""     // backend bool shown in the header switch
    property string listProp: ""       // backend array of { iconName, title, subtitle, active }

    function back() {
        QQC2.StackView.view.pop();
    }

    GlassTile {
        anchors.fill: parent
        anchors.margins: Tokens.padding
        accessibleName: page.title

        PageHeader {
            id: header
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Tokens.tileInset
            title: page.title
            showSwitch: page.switchProp.length > 0
            checked: !!page.backend && page.switchProp.length > 0 && page.backend[page.switchProp]
            onBack: page.back()
            onToggled: page.backend.toggle()
        }

        Rectangle {
            id: separator
            anchors.top: header.bottom
            anchors.topMargin: Tokens.spacing
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Tokens.tileInset
            anchors.rightMargin: Tokens.tileInset
            height: 1
            color: Tokens.separator
        }

        ListView {
            id: list
            anchors.top: separator.bottom
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Tokens.spacing
            clip: true
            spacing: Tokens.px(2)
            boundsBehavior: Flickable.StopAtBounds
            model: !!page.backend && page.listProp.length > 0 ? page.backend[page.listProp] : []
            QQC2.ScrollBar.vertical: PC3.ScrollBar {}

            delegate: ListRow {
                required property var modelData
                width: ListView.view.width
                iconName: modelData.iconName
                title: modelData.title
                subtitle: modelData.subtitle
                active: modelData.active
            }
        }

        PC3.Label {
            anchors.centerIn: list
            visible: list.count === 0
            text: i18n("Nothing to show")
            color: Tokens.textSecondary
            font.pixelSize: Tokens.subtitleSize
        }
    }
}
