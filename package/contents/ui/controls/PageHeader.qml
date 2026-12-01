import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import "../theme"

// Detail page header: back button, title, optional switch.
RowLayout {
    id: header

    property string title
    property bool showSwitch: false
    property bool checked: false

    signal back()
    signal toggled()

    spacing: Tokens.spacing

    IconButton {
        iconName: "go-previous-symbolic"
        size: Tokens.px(28)
        accessibleName: i18n("Back")
        onClicked: header.back()
    }

    PC3.Label {
        Layout.fillWidth: true
        text: header.title
        color: Tokens.textColor
        font.pixelSize: Tokens.headerSize
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    PC3.Switch {
        visible: header.showSwitch
        checked: header.checked
        Accessible.name: header.title
        onToggled: header.toggled()
    }
}
