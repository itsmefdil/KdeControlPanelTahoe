import QtQuick
import QtQuick.Dialogs
import org.kde.kcmutils as KCMUtils
import org.kde.kdeconnect as KDEConnect

// Real "AirDrop" backend: KDE Connect.
// KDE Connect has no global on/off, so the toggle opens the device page instead,
// and the tile shows "on" while at least one paired device is reachable.
//
// Interface used by the Connectivity tile / AirDropPage:
//   available, enabled (= a device is reachable), toggleable (false), reachableCount
//   devices — model, roles: name, deviceId, iconName, status (1 = paired, 2 = reachable)
//   isReachable(status), sendFiles(deviceId), ring(deviceId), openSettings()
QtObject {
    id: backend

    readonly property bool available: true
    readonly property bool toggleable: false
    readonly property bool enabled: reachableCount > 0
    property int reachableCount: 0

    readonly property var devices: KDEConnect.DevicesModel {}

    function isReachable(status) {
        return (status & 2) !== 0;
    }

    // Count reachable devices; re-evaluated whenever a row's status changes.
    readonly property var counter: Instantiator {
        model: backend.devices
        delegate: QtObject {
            required property int status
            onStatusChanged: backend.recount()
        }
        onObjectAdded: backend.recount()
        onObjectRemoved: backend.recount()
    }

    function recount() {
        let n = 0;
        for (let i = 0; i < counter.count; ++i) {
            const o = counter.objectAt(i);
            if (o && isReachable(o.status)) {
                ++n;
            }
        }
        reachableCount = n;
    }

    // ── Actions ───────────────────────────────────────────────────────────
    readonly property var exec: Exec {}
    property string pendingDeviceId: ""

    // Lives in the backend (not the page) so it survives the popup closing
    // when the dialog takes focus.
    readonly property var fileDialog: FileDialog {
        title: i18n("Send Files")
        fileMode: FileDialog.OpenFiles
        onAccepted: {
            for (const url of selectedFiles) {
                backend.exec.run("kdeconnect-cli -d " + backend.exec.quote(backend.pendingDeviceId)
                                 + " --share " + backend.exec.quote(url.toString()));
            }
        }
    }

    function sendFiles(deviceId) {
        pendingDeviceId = deviceId;
        fileDialog.open();
    }

    function ring(deviceId) {
        exec.run("kdeconnect-cli -d " + exec.quote(deviceId) + " --ring");
    }

    function openSettings() {
        KCMUtils.KCMLauncher.openSystemSettings("kcm_kdeconnect");
    }
}
