import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "theme"
import "pages"

// Popup content. Fixed size (no window resize while navigating = no Wayland jank);
// pages slide in with fade + scale inside a StackView.
Item {
    id: full

    property QtObject backends
    property var config
    property bool expanded: false

    signal closeRequested()

    Layout.preferredWidth: Tokens.popupWidth
    Layout.preferredHeight: Tokens.popupHeight
    Layout.minimumWidth: Tokens.popupWidth
    Layout.minimumHeight: Tokens.popupHeight
    Layout.maximumWidth: Tokens.popupWidth
    Layout.maximumHeight: Tokens.popupHeight

    // Feed theme colors into the tokens.
    Binding { target: Tokens; property: "textColor"; value: Kirigami.Theme.textColor }
    Binding { target: Tokens; property: "backgroundColor"; value: Kirigami.Theme.backgroundColor }
    Binding { target: Tokens; property: "accentColor"; value: Kirigami.Theme.highlightColor }

    onExpandedChanged: {
        if (expanded) {
            if (backends.display) backends.display.refresh();
            if (backends.network) backends.network.scan();
            home.reveal();
            stack.forceActiveFocus();
        } else if (stack.depth > 1) {
            // Reset to the grid while hidden so the next open starts at home.
            stack.pop(null, QQC2.StackView.Immediate);
        }
    }
    Component.onCompleted: if (expanded) home.reveal()

    function openPage(name) {
        const b = backends;
        const pages = {
            wifi:       { component: wifiPage,       props: { backend: b.network } },
            bluetooth:  { component: bluetoothPage,  props: { backend: b.bluetooth } },
            airdrop:    { component: airDropPage,    props: { backend: b.kdeconnect } },
            nowplaying: { component: nowPlayingPage, props: { backend: b.media } },
            focus:      { component: focusPage,      props: { backend: b.focus } },
            sound:      { component: soundPage,      props: { backend: b.sound } },
            display:    { component: displayPage,    props: { backend: b.display } }
        };
        // A missing backend means the package is not installed: nothing to open.
        if (pages[name] && pages[name].props.backend) {
            stack.push(pages[name].component, pages[name].props);
        }
    }

    Component {
        id: nowPlayingPage
        NowPlayingPage {}
    }
    Component {
        id: focusPage
        FocusPage {}
    }
    Component {
        id: wifiPage
        WifiPage {}
    }
    Component {
        id: bluetoothPage
        BluetoothPage {}
    }
    Component {
        id: airDropPage
        AirDropPage {}
    }
    Component {
        id: soundPage
        SoundPage {}
    }
    Component {
        id: displayPage
        DisplayPage {}
    }

    Keys.onEscapePressed: event => {
        if (stack.depth > 1) {
            stack.pop();
            event.accepted = true;
        } else {
            event.accepted = false;
        }
    }

    // Fixed size, top-left: identical in the panel popup and in a larger preview window.
    QQC2.StackView {
        id: stack
        x: 0
        y: 0
        width: Tokens.popupWidth
        height: Tokens.popupHeight
        clip: true
        focus: true

        // Keyboard: whichever page is shown owns the focus, so Tab starts inside it.
        onCurrentItemChanged: if (currentItem) currentItem.forceActiveFocus()

        initialItem: HomePage {
            id: home
            backends: full.backends
            config: full.config
            onOpenPage: name => full.openPage(name)
            onCloseRequested: full.closeRequested()
        }

        pushEnter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.page; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 0.94; to: 1; duration: Tokens.page; easing.type: Easing.OutQuint }
            }
        }
        pushExit: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.normal; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 1; to: 1.04; duration: Tokens.page; easing.type: Easing.OutQuint }
            }
        }
        popEnter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.page; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 1.04; to: 1; duration: Tokens.page; easing.type: Easing.OutQuint }
            }
        }
        popExit: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.normal; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 1; to: 0.94; duration: Tokens.page; easing.type: Easing.OutQuint }
            }
        }
    }
}
