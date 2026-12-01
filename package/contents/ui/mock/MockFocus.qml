import QtQuick

// Mock Do Not Disturb backend. Interface: enabled, modes, toggle()
QtObject {
    property bool enabled: false
    readonly property var modes: [
        { iconName: "weather-clear-night-symbolic", title: i18n("Do Not Disturb"), subtitle: enabled ? i18n("On") : i18n("Off"), active: enabled },
        { iconName: "chronometer-symbolic", title: i18n("For 1 hour"), subtitle: "", active: false },
        { iconName: "view-calendar-symbolic", title: i18n("Until tomorrow"), subtitle: "", active: false }
    ]
    function toggle() { enabled = !enabled }
}
