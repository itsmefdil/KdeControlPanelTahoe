import QtQuick
import org.kde.kcmutils as KCMUtils
import org.kde.notificationmanager as NotificationManager

// Real Focus backend: Plasma's Do Not Disturb (shared with the notifications applet).
//
// Interface used by the Focus tile / FocusPage:
//   enabled, subtitle, canEnableUntilEvening
//   toggle(), enableFor(minutes), enableUntilEvening(), enableUntilTomorrow(),
//   enableIndefinitely(), disable(), openSettings()
QtObject {
    id: backend

    readonly property var settings: NotificationManager.Settings {
        live: true
    }

    // "now" ticks so the state flips by itself when a timed DND runs out.
    property date now: new Date()
    readonly property var clock: Timer {
        interval: 30000
        repeat: true
        running: true
        onTriggered: backend.now = new Date()
    }

    readonly property date until: settings.notificationsInhibitedUntil
    readonly property bool inhibitedByTime: !isNaN(until.getTime()) && until > now
    readonly property bool inhibitedByApp: settings.notificationsInhibitedByApplication
    readonly property bool inhibitedBySystem: (settings.inhibitNotificationsWhenScreensMirrored && settings.screensMirrored)
                                           || (settings.inhibitNotificationsWhenFullscreen && settings.fullscreenFocused)
    readonly property bool enabled: inhibitedByTime || inhibitedByApp || inhibitedBySystem

    // Anything set further than ~half a year ahead means "until turned off".
    readonly property bool indefinite: inhibitedByTime && (until - now) > 180 * 24 * 3600 * 1000

    readonly property bool canEnableUntilEvening: now.getHours() < 18

    readonly property string subtitle: {
        if (!enabled) {
            return i18n("Off");
        }
        if (inhibitedByTime && !indefinite) {
            const sameDay = until.toDateString() === now.toDateString();
            const time = Qt.formatTime(until, Qt.locale().timeFormat(Locale.ShortFormat));
            return sameDay ? i18n("On until %1", time)
                           : i18n("On until %1", Qt.formatDateTime(until, "ddd " + Qt.locale().timeFormat(Locale.ShortFormat)));
        }
        if (inhibitedByApp && !inhibitedByTime) {
            return i18n("On — requested by %1", settings.notificationInhibitionApplications.join(", "));
        }
        return i18n("Do Not Disturb");
    }

    function setUntil(date) {
        settings.notificationsInhibitedUntil = date;
        settings.save();
        now = new Date();
    }

    function enableFor(minutes) {
        setUntil(new Date(Date.now() + minutes * 60 * 1000));
    }

    function enableUntilEvening() {
        const d = new Date();
        d.setHours(18, 0, 0, 0);
        setUntil(d);
    }

    function enableUntilTomorrow() {
        const d = new Date();
        d.setDate(d.getDate() + 1);
        d.setHours(8, 0, 0, 0);
        setUntil(d);
    }

    // Same convention as the Plasma notifications applet: one year ahead.
    function enableIndefinitely() {
        const d = new Date();
        d.setFullYear(d.getFullYear() + 1);
        setUntil(d);
    }

    // Same steps as the Plasma notifications applet uses to turn DND off.
    function disable() {
        settings.notificationsInhibitedUntil = undefined;
        settings.revokeApplicationInhibitions();
        settings.screensMirrored = false;
        settings.fullscreenFocused = false;
        settings.save();
        now = new Date();
    }

    function toggle() {
        if (enabled) {
            disable();
        } else {
            enableIndefinitely();
        }
    }

    function openSettings() {
        KCMUtils.KCMLauncher.openSystemSettings("kcm_notifications");
    }
}
