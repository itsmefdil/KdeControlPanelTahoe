import QtQuick
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// Generic list page for features that do not have their own page yet:
// header (+ optional switch) and a list read from the backend.
PageFrame {
    id: page

    property QtObject backend
    property string switchProp: ""     // backend bool shown in the header switch
    property string listProp: ""       // backend array of { iconName, title, subtitle, active }

    showSwitch: switchProp.length > 0
    checked: !!backend && switchProp.length > 0 && backend[switchProp]
    onToggled: backend.toggle()

    Repeater {
        id: rows
        model: !!page.backend && page.listProp.length > 0 ? page.backend[page.listProp] : []

        delegate: ListRow {
            required property var modelData
            width: page.contentWidth
            iconName: modelData.iconName
            title: modelData.title
            subtitle: modelData.subtitle
            active: modelData.active
        }
    }

    PC3.Label {
        width: page.contentWidth
        topPadding: Tokens.px(40)
        horizontalAlignment: Text.AlignHCenter
        visible: rows.count === 0
        text: i18n("Nothing to show")
        color: Tokens.textSecondary
        font.pixelSize: Tokens.subtitleSize
    }
}
