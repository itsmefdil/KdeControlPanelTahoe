import QtQuick
import org.kde.plasma.workspace.dbus as DBus

// Desktop actions behind the 1×1 tiles.
//   Stage Manager    → a KWin effect shortcut ("Overview" or "Grid View", configurable)
//   Screen Mirroring → the KScreen display-mode picker (same as Meta+P)
//
// Interface used by the home grid:
//   overviewShortcut, overview(), screenMirroring()
QtObject {
    id: backend

    property string overviewShortcut: "Overview"

    function call(message) {
        const reply = DBus.SessionBus.asyncCall(message);
        reply.finished.connect(() => {
            if (reply.isError) {
                console.warn("KdeControlPanelTahoe:", message.member, "failed:", reply.error.message);
            }
        });
    }

    function overview() {
        call({
            service: "org.kde.kglobalaccel",
            path: "/component/kwin",
            iface: "org.kde.kglobalaccel.Component",
            member: "invokeShortcut",
            arguments: [overviewShortcut],
            signature: "(s)"
        });
    }

    function screenMirroring() {
        call({
            service: "org.kde.kscreen.osdService",
            path: "/org/kde/kscreen/osdService",
            iface: "org.kde.kscreen.osdService",
            member: "showActionSelector",
            arguments: [],
            signature: ""
        });
    }
}
