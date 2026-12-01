import QtQuick
import org.kde.kirigami as Kirigami
import "../theme"

// Base "liquid glass" module: translucent rounded card with a soft top highlight,
// hover tint, press scale and a staggered reveal animation.
Item {
    id: tile

    property real radius: Tokens.radiusModule
    // When true, the whole tile is clickable (emits clicked). Children with their own
    // MouseAreas (toggles, buttons) still win because they sit above this one.
    property bool interactive: false
    property bool active: false          // filled with accent (used by 1×1 toggles)
    property int revealIndex: 0
    property string accessibleName: ""

    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    default property alias content: body.data

    signal clicked()
    signal detailRequested()

    Accessible.role: interactive ? Accessible.Button : Accessible.Grouping
    Accessible.name: accessibleName
    Accessible.onPressAction: tile.clicked()

    activeFocusOnTab: interactive
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            tile.clicked();
            event.accepted = true;
        }
    }

    scale: pressed && interactive ? Tokens.pressScale : 1
    Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }

    Kirigami.ShadowedRectangle {
        id: bg
        anchors.fill: parent
        radius: tile.radius
        color: tile.active ? Tokens.accentColor
             : (tile.interactive && tile.hovered) ? Tokens.tileBgHover
             : Tokens.tileBg
        border.width: 1
        border.color: tile.active ? "transparent" : Tokens.tileBorder
        shadow.size: Tokens.px(10)
        shadow.yOffset: Tokens.px(2)
        shadow.color: Tokens.tileShadow
        Behavior on color { ColorAnimation { duration: Tokens.normal; easing.type: Easing.OutCubic } }
    }

    // Soft highlight along the top edge — cheap fake of the Tahoe glass rim.
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, tile.radius - 1)
        visible: !tile.active
        gradient: Gradient {
            GradientStop { position: 0.0; color: Tokens.tileHighlight }
            GradientStop { position: 0.45; color: "transparent" }
        }
    }

    // Keyboard focus ring
    Rectangle {
        anchors.fill: parent
        anchors.margins: -2
        radius: tile.radius + 2
        color: "transparent"
        border.width: 2
        border.color: Tokens.focusRing
        visible: tile.activeFocus
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: tile.interactive
        hoverEnabled: true
        cursorShape: tile.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => m.button === Qt.RightButton ? tile.detailRequested() : tile.clicked()
        onPressAndHold: tile.detailRequested()
    }

    Item {
        id: body
        anchors.fill: parent
    }

    // ── Reveal (played each time the popup opens) ─────────────────────────
    transform: Translate { id: shift }

    function reveal() {
        if (!Tokens.motion || !Tokens.revealEnabled) {
            return;
        }
        revealAnim.restart();
    }

    SequentialAnimation {
        id: revealAnim
        PropertyAction { target: tile; property: "opacity"; value: 0 }
        PropertyAction { target: shift; property: "y"; value: Tokens.px(6) }
        PauseAnimation { duration: tile.revealIndex * Tokens.stagger }
        ParallelAnimation {
            NumberAnimation { target: tile; property: "opacity"; to: 1; duration: Tokens.normal; easing.type: Easing.OutCubic }
            NumberAnimation { target: shift; property: "y"; to: 0; duration: Tokens.page; easing.type: Easing.OutQuint }
        }
    }
}
