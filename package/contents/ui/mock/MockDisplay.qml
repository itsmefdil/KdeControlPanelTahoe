import QtQuick

// Mock brightness backend. Interface: available, brightness (0-100), options, setBrightness(v)
QtObject {
    property bool available: true
    property real brightness: 70
    property bool nightLight: false
    property bool darkMode: true
    readonly property var options: [
        { iconName: "redshift-status-on-symbolic", title: i18n("Night Light"), subtitle: nightLight ? i18n("On") : i18n("Off"), active: nightLight },
        { iconName: "color-mode-black-white-symbolic", title: i18n("Dark Mode"), subtitle: darkMode ? i18n("On") : i18n("Off"), active: darkMode }
    ]
    function setBrightness(v) { brightness = v }
}
