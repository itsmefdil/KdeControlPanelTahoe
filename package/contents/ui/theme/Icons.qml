pragma Singleton

import QtQuick

// Bundled glyph set (contents/icons/glyphs/*.svg), so the control center looks the
// same under every icon theme. All glyphs are monochrome masks; components tint
// them with Kirigami.Icon { isMask: true; color: … }.
//
// Files carry a "tahoe-" prefix: the icon loader matches bundled SVGs by base name,
// so a plain "forward.svg" or "bluetooth.svg" would be replaced by the theme's icon.
//
// Components take a glyph *name* ("wifi", "play" …) and resolve it with src().
// Names that are not glyphs (application icons such as "firefox") pass through to
// the icon theme unchanged.
QtObject {
    readonly property var names: [
        "airdrop", "backward", "bell", "bluetooth", "calendar", "chevron-left",
        "chevron-right", "close", "contrast", "desktop", "device", "ethernet",
        "forward", "gamepad", "headphones", "keyboard", "laptop", "moon", "mouse",
        "music", "night-shift", "pause", "phone", "play", "plus", "screen-mirroring",
        "send", "speaker", "speaker-high", "speaker-low", "speaker-medium",
        "speaker-mute", "stage-manager", "sun", "tablet", "timer", "tv", "watch",
        "wifi", "wifi-1", "wifi-2"
    ]

    function src(name) {
        if (!name) {
            return "";
        }
        return names.indexOf(name) >= 0 ? Qt.resolvedUrl("../../icons/glyphs/tahoe-" + name + ".svg") : name;
    }

    function volume(percent, muted) {
        return muted || percent <= 0 ? "speaker-mute"
             : percent < 34 ? "speaker-low"
             : percent < 67 ? "speaker-medium"
             : "speaker-high";
    }

    // NetworkManager ConnectionIcon ("network-wireless-80-locked",
    // "network-wireless-signal-ok", "network-wired-activated" …) → glyph.
    function network(connectionIcon) {
        const s = (connectionIcon || "").toLowerCase();
        if (s.indexOf("wired") >= 0) {
            return "ethernet";
        }
        const m = s.match(/wireless-(?:connected-)?(\d+)/);
        if (m) {
            const n = parseInt(m[1]);
            return n >= 60 ? "wifi" : n >= 30 ? "wifi-2" : "wifi-1";
        }
        if (s.indexOf("weak") >= 0 || s.indexOf("none") >= 0) {
            return "wifi-1";
        }
        if (s.indexOf("ok") >= 0) {
            return "wifi-2";
        }
        return "wifi";
    }

    // Device type hint from BlueZ ("audio-headset", "input-mouse", "phone" …),
    // KDE Connect ("smartphone-symbolic", "tablet-symbolic" …) or PulseAudio
    // (port icon / form factor) → glyph. Order matters: "headphone" before "phone".
    function device(hint, fallback) {
        const s = (hint || "").toLowerCase();
        const table = [
            [["headset", "headphone", "hands-free", "earbud"], "headphones"],
            [["phone"], "phone"],
            [["tablet"], "tablet"],
            [["laptop"], "laptop"],
            [["tv", "television"], "tv"],
            [["computer", "desktop", "display", "monitor", "hdmi"], "desktop"],
            [["speaker", "audio-card", "speakers"], "speaker"],
            [["mouse"], "mouse"],
            [["keyboard"], "keyboard"],
            [["gaming", "gamepad", "joystick"], "gamepad"],
            [["watch"], "watch"],
        ];
        if (s.length > 0) {
            for (const [keys, glyph] of table) {
                if (keys.some(k => s.indexOf(k) >= 0)) {
                    return glyph;
                }
            }
        }
        return fallback || "device";
    }
}
