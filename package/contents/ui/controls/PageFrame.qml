import QtQuick
import QtQuick.Controls as QQC2
import "../theme"

// Shared chrome for every detail page: one glass module with header, separator,
// scrollable body and an optional footer button ("Sound Settings…").
Item {
    id: frame

    property string title
    property bool showSwitch: false
    property bool checked: false
    property string footerText: ""

    // Body content goes into a Flickable column; long pages scroll.
    default property alias content: column.data
    readonly property int contentWidth: column.width

    signal toggled()
    signal footerClicked()

    function back() {
        QQC2.StackView.view.pop();
    }

    GlassTile {
        anchors.fill: parent
        anchors.margins: Tokens.padding
        accessibleName: frame.title

        PageHeader {
            id: header
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Tokens.tileInset
            title: frame.title
            showSwitch: frame.showSwitch
            checked: frame.checked
            onBack: frame.back()
            onToggled: frame.toggled()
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

        Flickable {
            id: flick
            anchors.top: separator.bottom
            anchors.bottom: footer.visible ? footer.top : parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: Tokens.spacing
            anchors.bottomMargin: footer.visible ? Tokens.spacingSmall : Tokens.spacing
            anchors.leftMargin: Tokens.spacing
            anchors.rightMargin: Tokens.spacing
            clip: true
            contentWidth: width
            contentHeight: column.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            QQC2.ScrollBar.vertical: QQC2.ScrollBar {
                policy: flick.contentHeight > flick.height ? QQC2.ScrollBar.AsNeeded : QQC2.ScrollBar.AlwaysOff
            }

            Column {
                id: column
                width: flick.width
                spacing: Tokens.spacingSmall
            }
        }

        FooterButton {
            id: footer
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Tokens.spacing
            visible: frame.footerText.length > 0
            text: frame.footerText
            onClicked: frame.footerClicked()
        }
    }
}
