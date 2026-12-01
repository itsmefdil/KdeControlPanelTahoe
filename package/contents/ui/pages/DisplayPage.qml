import QtQuick
import "../controls"
import "../theme"

// Display detail: brightness per monitor, Dark Mode, Night Light.
PageFrame {
    id: page

    property QtObject backend

    readonly property bool multipleDisplays: backend.displays.length > 1

    title: i18n("Display")
    footerText: i18n("Display Settings…")
    onFooterClicked: backend.openSettings()

    Repeater {
        model: page.backend.displays

        delegate: Column {
            required property var modelData
            width: page.contentWidth
            spacing: 0

            SectionLabel {
                width: parent.width
                visible: page.multipleDisplays
                text: modelData.label
            }

            TahoeSlider {
                width: parent.width
                iconName: "brightness-high-symbolic"
                accessibleName: i18n("Brightness of %1", modelData.label)
                value: modelData.percent
                onMoved: page.backend.setDisplayBrightness(modelData.displayName, value)
            }
        }
    }

    SectionLabel {
        width: page.contentWidth
        visible: !page.backend.available
        text: i18n("Brightness control is not available")
    }

    Item { width: 1; height: Tokens.spacing }

    ToggleRow {
        width: page.contentWidth
        iconName: "contrast-symbolic"
        title: i18n("Dark Mode")
        subtitle: page.backend.darkMode ? page.backend.darkScheme : page.backend.lightScheme
        checked: page.backend.darkMode
        onToggled: page.backend.toggleDarkMode()
        onDetailRequested: page.backend.toggleDarkMode()
    }

    Item { width: 1; height: Tokens.spacingSmall }

    ToggleRow {
        width: page.contentWidth
        visible: page.backend.nightLightAvailable
        iconName: "redshift-status-on-symbolic"
        title: i18n("Night Light")
        subtitle: !page.backend.nightLightConfigured ? i18n("Not set up — open settings")
                : page.backend.nightLight ? i18n("On")
                : i18n("Off until turned back on")
        checked: page.backend.nightLight
        onToggled: page.backend.toggleNightLight()
        onDetailRequested: page.backend.openNightLightSettings()
    }
}
