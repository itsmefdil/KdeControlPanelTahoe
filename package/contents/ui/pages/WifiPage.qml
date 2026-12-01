import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// Wi-Fi detail: on/off switch, network list (active first), inline password entry.
PageFrame {
    id: page

    property QtObject backend
    // ItemUniqueName of the row that shows the password field.
    property string passwordFor: ""

    title: i18n("Wi-Fi")
    showSwitch: true
    checked: backend.enabled
    onToggled: backend.toggle()
    footerText: i18n("Wi-Fi Settings…")
    onFooterClicked: backend.openSettings()

    Component.onCompleted: backend.scan()

    // Rescan while the page is open (NetworkManager rate-limits this itself).
    Timer {
        interval: 10000
        repeat: true
        running: page.backend.enabled
        onTriggered: page.backend.scan()
    }

    SectionLabel {
        width: page.contentWidth
        text: page.backend.scanning ? i18n("Searching for networks…") : i18n("Networks")
        visible: page.backend.enabled
    }

    Repeater {
        id: list
        model: page.backend.enabled ? page.backend.networks : null

        delegate: Column {
            id: entry

            required property var model
            readonly property bool active: page.backend.isActive(model)
            readonly property bool activating: page.backend.isActivating(model)
            readonly property bool askingPassword: page.passwordFor === model.ItemUniqueName

            onAskingPasswordChanged: {
                if (askingPassword) {
                    password.text = "";
                    password.forceActiveFocus();
                }
            }

            width: page.contentWidth
            spacing: 0

            ListRow {
                width: parent.width
                iconName: entry.model.ConnectionIcon
                fallbackIcon: "network-wireless-symbolic"
                title: entry.model.Name
                subtitle: entry.active ? i18n("Connected")
                        : entry.activating ? i18n("Connecting…")
                        : entry.model.Uuid ? i18n("Saved")
                        : ""
                active: entry.active
                busy: entry.activating
                onClicked: {
                    if (entry.active || entry.activating) {
                        return;
                    }
                    if (page.backend.needsPassword(entry.model)) {
                        page.passwordFor = entry.askingPassword ? "" : entry.model.ItemUniqueName;
                    } else {
                        page.passwordFor = "";
                        page.backend.activate(entry.model);
                    }
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: entry.active
                    size: Tokens.px(26)
                    iconName: "network-disconnect-symbolic"
                    accessibleName: i18n("Disconnect")
                    onClicked: page.backend.disconnect(entry.model)
                }
            }

            // Inline password entry (only for new WPA/WEP networks).
            Item {
                width: parent.width
                height: entry.askingPassword ? passwordRow.implicitHeight + Tokens.spacing : 0
                clip: true
                Behavior on height { NumberAnimation { duration: Tokens.normal; easing.type: Easing.OutCubic } }

                RowLayout {
                    id: passwordRow
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: Tokens.px(40)
                    anchors.rightMargin: Tokens.spacingSmall
                    anchors.top: parent.top
                    spacing: Tokens.spacingSmall

                    PC3.TextField {
                        id: password
                        Layout.fillWidth: true
                        echoMode: TextInput.Password
                        placeholderText: i18n("Password")
                        onAccepted: if (join.enabled) join.clicked()
                    }
                    PC3.Button {
                        id: join
                        text: i18n("Join")
                        enabled: password.text.length >= page.backend.minPasswordLength(entry.model)
                        onClicked: {
                            page.backend.activate(entry.model, password.text);
                            page.passwordFor = "";
                        }
                    }
                }
            }
        }
    }

    PC3.Label {
        width: page.contentWidth
        topPadding: Tokens.px(40)
        horizontalAlignment: Text.AlignHCenter
        visible: !page.backend.enabled
        text: i18n("Wi-Fi is turned off")
        color: Tokens.textSecondary
        font.pixelSize: Tokens.subtitleSize
    }
}
