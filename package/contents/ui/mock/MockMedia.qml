import QtQuick

// Mock MPRIS backend.
// Interface: hasPlayer, playing, title, artist, artUrl, players, playPause(), next(), previous()
QtObject {
    property bool hasPlayer: true
    property bool playing: true
    property string title: "Midnight Drive"
    property string artist: "Example Artist"
    property url artUrl: ""
    readonly property var players: [
        { iconName: "folder-music-symbolic", title: "Elisa", subtitle: title + " — " + artist, active: true },
        { iconName: "internet-web-browser-symbolic", title: "Firefox", subtitle: i18n("Paused"), active: false }
    ]
    function playPause() { playing = !playing }
    function next() { title = "Next Song" }
    function previous() { title = "Midnight Drive" }
}
