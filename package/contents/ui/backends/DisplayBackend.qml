import QtQuick
import org.kde.kcmutils as KCMUtils
import org.kde.plasma.private.brightnesscontrolplugin
import org.kde.plasma.workspace.dbus as DBus

// Real display backend: screen brightness (PowerDevil), Night Light (KWin),
// Dark Mode (switches between a light and a dark color scheme).
//
// Interface used by DisplayPage / the Display tile:
//   available, brightness (0-100), displays [{ displayName, label, percent, isInternal }]
//   setBrightness(v), setDisplayBrightness(displayName, v)
//   darkMode, toggleDarkMode()
//   nightLightAvailable, nightLightConfigured, nightLight, toggleNightLight()
//   refresh(), openSettings(), openNightLightSettings()
QtObject {
    id: backend

    // Optional overrides from the config; empty = detect automatically.
    property string lightSchemeOverride: ""
    property string darkSchemeOverride: ""

    // ── Brightness ────────────────────────────────────────────────────────
    readonly property var screenControl: ScreenBrightnessControl {
        isSilent: true   // no OSD while using the slider, like macOS
    }

    property var displays: []
    readonly property bool available: screenControl.isBrightnessAvailable && displays.length > 0
    readonly property var primary: {
        for (const d of displays) {
            if (d.isInternal) {
                return d;
            }
        }
        return displays.length > 0 ? displays[0] : null;
    }
    readonly property real brightness: primary ? primary.percent : 0

    // Mirrors the display model into a plain JS array of live objects.
    readonly property var displayCollector: Instantiator {
        model: backend.screenControl.displays
        delegate: QtObject {
            required property string displayName
            required property string label
            required property int brightness
            required property int maxBrightness
            required property bool isInternal
            readonly property real percent: maxBrightness > 0 ? Math.round(brightness / maxBrightness * 100) : 0
        }
        onObjectAdded: (index, object) => backend.rebuildDisplays()
        onObjectRemoved: (index, object) => backend.rebuildDisplays()
    }

    function rebuildDisplays() {
        const list = [];
        for (let i = 0; i < displayCollector.count; ++i) {
            const o = displayCollector.objectAt(i);
            if (o) {
                list.push(o);
            }
        }
        displays = list;
    }

    function setDisplayBrightness(displayName, percent) {
        for (const d of displays) {
            if (d.displayName === displayName) {
                // Never go fully black: keep at least one hardware step.
                const raw = Math.max(1, Math.round(percent / 100 * d.maxBrightness));
                screenControl.setBrightness(d.displayName, raw);
            }
        }
    }

    // The main slider moves every display to the same level.
    function setBrightness(percent) {
        for (const d of displays) {
            setDisplayBrightness(d.displayName, percent);
        }
    }

    // ── Night Light ───────────────────────────────────────────────────────
    // NightLightInhibitor is a singleton shared with the built-in brightness applet.
    // KWin's Night Light state, live over D-Bus (no polling).
    readonly property var nightLightProps: DBus.Properties {
        busType: DBus.BusType.Session
        service: "org.kde.KWin.NightLight"
        path: "/org/kde/KWin/NightLight"
        iface: "org.kde.KWin.NightLight"
    }
    readonly property bool nightLightAvailable: nightLightProps.properties.available === true
    readonly property bool nightLightConfigured: nightLightProps.properties.enabled === true
    readonly property bool nightLight: nightLightConfigured && !NightLightInhibitor.inhibited

    function toggleNightLight() {
        if (nightLightConfigured) {
            NightLightInhibitor.toggleInhibition();
        } else {
            openNightLightSettings();
        }
    }

    // ── Dark Mode ─────────────────────────────────────────────────────────
    property string currentScheme: ""
    property var schemes: []
    readonly property string lightScheme: lightSchemeOverride || pairFor(false)
    readonly property string darkScheme: darkSchemeOverride || pairFor(true)
    readonly property bool darkMode: currentScheme.length > 0 && currentScheme === darkScheme

    // WhiteSurDark ↔ WhiteSur, BreezeDark ↔ BreezeLight, FooDark ↔ FooLight …
    function pairFor(dark) {
        const base = currentScheme.replace(/(Dark|Light)$/, "");
        const candidates = dark ? [base + "Dark"] : [base + "Light", base];
        for (const c of candidates) {
            if (schemes.indexOf(c) !== -1) {
                return c;
            }
        }
        return dark ? "BreezeDark" : "BreezeLight";
    }

    function toggleDarkMode() {
        const target = darkMode ? lightScheme : darkScheme;
        currentScheme = target;   // optimistic, so the toggle animates right away
        exec.run("plasma-apply-colorscheme " + exec.quote(target), () => readScheme());
    }

    function readScheme() {
        exec.run("kreadconfig6 --file kdeglobals --group General --key ColorScheme",
                 (code, out) => { if (code === 0 && out) currentScheme = out; });
    }

    // ── Misc ──────────────────────────────────────────────────────────────
    readonly property var exec: Exec {}

    function refresh() {
        readScheme();
        exec.run("plasma-apply-colorscheme --list-schemes", (code, out) => {
            if (code !== 0) {
                return;
            }
            const list = [];
            for (const line of out.split("\n")) {
                const m = line.match(/^\s*\*\s+(\S+)/);
                if (m) {
                    list.push(m[1]);
                }
            }
            schemes = list;
        });
    }

    function openSettings() {
        KCMUtils.KCMLauncher.openSystemSettings("kcm_kscreen");
    }

    function openNightLightSettings() {
        KCMUtils.KCMLauncher.openSystemSettings("kcm_nightlight");
    }

    Component.onCompleted: refresh()
}
