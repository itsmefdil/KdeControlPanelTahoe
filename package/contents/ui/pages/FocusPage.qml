import QtQuick
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// Focus detail: Do Not Disturb switch plus quick durations.
PageFrame {
    id: page

    property QtObject backend

    title: i18n("Focus")
    footerText: i18n("Notification Settings…")
    onFooterClicked: backend.openSettings()

    // Badge turns accent when on; click toggles (same row style as every other page).
    ListRow {
        width: page.contentWidth
        iconName: "weather-clear-night-symbolic"
        title: i18n("Do Not Disturb")
        subtitle: page.backend.subtitle
        active: page.backend.enabled
        onClicked: page.backend.toggle()
    }

    SectionLabel {
        width: page.contentWidth
        text: i18n("Turn On")
    }

    ListRow {
        width: page.contentWidth
        iconName: "chronometer-symbolic"
        title: i18n("For 1 hour")
        emphasized: false
        onClicked: page.backend.enableFor(60)
    }
    ListRow {
        width: page.contentWidth
        visible: page.backend.canEnableUntilEvening
        iconName: "chronometer-symbolic"
        title: i18n("Until this evening")
        emphasized: false
        onClicked: page.backend.enableUntilEvening()
    }
    ListRow {
        width: page.contentWidth
        iconName: "view-calendar-symbolic"
        title: i18n("Until tomorrow morning")
        emphasized: false
        onClicked: page.backend.enableUntilTomorrow()
    }
    ListRow {
        width: page.contentWidth
        iconName: "weather-clear-night-symbolic"
        title: i18n("Until I turn it off")
        emphasized: false
        onClicked: page.backend.enableIndefinitely()
    }
}
