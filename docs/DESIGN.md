# KdeControlPanelTahoe — Design

A KDE Plasma 6 panel plasmoid modelled on the **macOS Tahoe (26) Control Center**:
glass-like modules, round toggles, wide sliders, and detail pages that open inside
the popup. Two goals drive every decision: **smooth** (consistent motion, no stutter)
and **tidy** (one grid system, uniform spacing and radii).

- Target: Plasma 6.6+, Qt 6, KF6
- Plugin ID: `com.github.kdecontrolpaneltahoe` (provisional)
- License: GPL-3.0-or-later (matches the Plasma ecosystem)
- Written from scratch — no code copied from KDE Control Station

---

## 1. Tile layout (follows the macOS Tahoe default)

A 4-column grid. Every tile spans 1×1, 2×1, 2×2 or 4×1 cells.

```
┌─────────────────────┬─────────────────────┐
│ (●) Wi-Fi           │  ┌──────┐           │
│     NetworkName     │  │ art  │ Title     │
│ (●) Bluetooth       │  └──────┘ Artist    │
│     On              │                     │
│ (●) AirDrop         │    ⏮    ⏯    ⏭      │
│     KDE Connect     │   Now Playing  2×2  │
├─────────────────────┼──────────┬──────────┤
│ (☾) Focus           │   (▣)    │   (⧉)    │
│     Do Not Disturb  │  Stage   │  Screen  │
│                2×1  │  Manager │ Mirroring│
├─────────────────────┴──────────┴──────────┤
│ Display                                   │
│ ☀ ━━━━━━━━━━━━━━━━━━━━━━━━━○              │
├───────────────────────────────────────────┤
│ Sound                                     │
│ 🔊 ━━━━━━━━━━━━━━━━━━━━○              ›   │
└───────────────────────────────────────────┘
```

| macOS tile        | Size   | KDE equivalent                                   | Click icon            | Click label / chevron → detail page        |
|-------------------|--------|--------------------------------------------------|-----------------------|--------------------------------------------|
| Wi-Fi             | 2×2*   | NetworkManager (`org.kde.plasma.networkmanagement`) | toggle wireless    | network list, connect, password            |
| Bluetooth         | (group)| BlueZ (`org.kde.bluezqt`)                        | toggle adapter        | device list, connect/disconnect            |
| AirDrop           | (group)| KDE Connect (`org.kde.kdeconnect`)               | open device list**    | paired devices, send files, ring           |
| Now Playing       | 2×2    | MPRIS (`org.kde.plasma.private.mpris`)           | play/pause/next/prev  | player picker, seek                        |
| Focus             | 2×1    | Do Not Disturb (`org.kde.notificationmanager`)   | toggle DND            | DND for 1 hour / until tomorrow / until off |
| Stage Manager     | 1×1    | KWin Overview (invoke shortcut over D-Bus)       | open Overview         | —                                          |
| Screen Mirroring  | 1×1    | KScreen OSD (`org.kde.kscreen.osdService`)       | open display picker   | —                                          |
| Display           | 4×1    | `org.kde.plasma.private.brightnesscontrolplugin` | drag brightness       | per monitor, Night Light, Dark Mode        |
| Sound             | 4×1    | `org.kde.plasma.private.volume`                  | drag volume           | output device, per-app volume              |

\* The Connectivity tile is a single 2×2 module with three rows (Wi-Fi, Bluetooth, AirDrop).
\** KDE Connect has no global on/off switch, so the circle opens the device list. If KDE Connect
is not installed the AirDrop row is hidden and the module stays balanced (two rows, centred).

Extra tiles (not in the Tahoe default, may become optional later): Battery, Keyboard Brightness,
Screenshot, standalone Dark Mode, standalone Night Light.

---

## 2. Design tokens

Every size, color and duration comes from one token set in `ui/theme/Tokens.qml` (a singleton).
Components contain no "magic" numbers.

### Size
| Token              | Value | Notes                                            |
|--------------------|-------|--------------------------------------------------|
| `cell`             | 70    | side of one grid cell                            |
| `gap`              | 10    | space between tiles (horizontal = vertical)      |
| `padding`          | 6     | popup padding (the Plasma dialog adds its own margin) |
| `popupWidth`       | 4·cell + 3·gap + 2·padding = **322** |                   |
| `popupHeight`      | 5·cell + 4·gap + 2·padding = **402** |                   |
| `radiusModule`     | 24    | 2×1, 2×2 and 4×1 tiles                           |
| `radiusSmall`      | cell/2 | 1×1 tiles → circle                              |
| `toggleSize`       | 32    | round toggle inside a module                     |
| `sliderTrack`      | 26    | slider track height (thick Tahoe style)          |

Everything is multiplied by the `scale` setting (default 100%).

### Color (follows the Plasma color scheme, light/dark automatically)
| Token            | Dark                         | Light                         |
|------------------|------------------------------|-------------------------------|
| `tileBg`         | white 8%                     | white 60%                     |
| `tileBgHover`    | white 12%                    | white 75%                     |
| `tileBorder`     | white 10% (1px)              | black 6%                      |
| `toggleOff`      | white 14%                    | black 7%                      |
| toggle on        | `Kirigami.Theme.highlightColor` | same                       |
| `iconOn`         | white                        | white                         |
| `textColor`      | `Kirigami.Theme.textColor`   | same                          |
| `textSecondary`  | textColor 60%                | textColor 55%                 |

Tile backgrounds are additionally multiplied by the *Tile opacity* setting.

Glass effect: the popup background uses KWin blur (Plasma dialog background + Plasma theme).
Tiles are translucent on top of it. Plasma cannot blur per tile, so the "liquid glass" look is
built from translucency, a thin border and a gradient highlight along the top edge.

### Typography
| Token          | Size | Weight   |
|----------------|------|----------|
| `titleSize`    | 13   | DemiBold |
| `subtitleSize` | 11   | Normal, color `textSecondary` |
| `headerSize`   | 15   | Bold (detail page title) |

---

## 3. Motion (the key to "smooth")

| Token          | Duration | Easing     | Used for                                         |
|----------------|----------|------------|--------------------------------------------------|
| `fast`         | 120ms    | OutCubic   | press feedback (scale 0.96), hover               |
| `normal`       | 220ms    | OutCubic   | toggle color, icon, slider value changes         |
| `page`         | 320ms    | OutQuint   | detail page in/out, tile reveal                  |

Rules:
1. **Press**: a tile shrinks to 0.96 while pressed and springs back with `fast`.
2. **Toggle**: the circle *cross-fades* from `toggleOff` → accent (`ColorAnimation`), never jumps.
3. **Detail pages**: `StackView` — the new page fades 0→1 and scales 0.94→1; the old page fades
   1→0 and scales 1→1.04. The popup size is **fixed** (no resize when navigating): resizing the
   popup window every frame looks choppy on Wayland, so long lists scroll inside the same size.
4. **Slider**: the knob grows slightly while dragged; values changed from outside (e.g. keyboard
   volume keys) animate with `normal`, while dragging follows the pointer 1:1 with no delay.
5. **Opening the popup**: tiles fade in and rise 6px, staggered by 15ms per tile (can be disabled).
6. The global animation setting is respected: if `Kirigami.Units.longDuration == 0`, every duration is 0.

---

## 4. Performance rules

- **No** `Qt5Compat.GraphicalEffects` (DropShadow, FastBlur) and no per-tile `layer.enabled`.
- Shadows and rounded corners use `Kirigami.ShadowedRectangle` / `ShadowedImage` (shader based, cheap).
- The home grid loads **synchronously** — no empty flash when the popup opens.
- Detail pages are created **on demand** when pushed and destroyed when popped.
- Backends are created **once** and shared by tiles and pages (no duplicated models).
- State comes from reactive models / D-Bus (`org.kde.plasma.workspace.dbus`). Shell commands
  (`Exec.qml`) are only used for one-shot actions and reads that have no D-Bus/QML API (color
  schemes, `kdeconnect-cli`), never for periodic polling.

---

## 5. Interaction & accessibility

- Click the circle = toggle. Click the label / module = open the detail page.
- Right-click / long-press on a tile = open the detail page as well.
- Scrolling over a slider changes its value (5% steps).
- Keyboard: Tab / Shift+Tab move between controls; Space toggles or presses; Enter opens the
  detail page of a focused toggle or slider and activates rows/buttons; ←/→ change sliders;
  `Esc` goes back (on the grid it closes the popup). Focus rings show only for keyboard focus.
- Every control has `Accessible.name` and `Accessible.role`.
- Strings are wrapped in `i18n()` (Plasma convention). No translations are shipped — the UI is
  English only by decision.

---

## 6. Project structure

```
KdeControlPanelTahoe/
├── package/                      # plasmoid contents (what gets installed)
│   ├── metadata.json
│   └── contents/
│       ├── config/
│       │   ├── main.xml          # config schema (scale, tile opacity, animations)
│       │   └── config.qml
│       ├── icons/
│       │   └── control-center-symbolic.svg   # panel icon
│       └── ui/
│           ├── main.qml          # PlasmoidItem, config → tokens
│           ├── CompactRepresentation.qml   # panel icon
│           ├── FullRepresentation.qml      # StackView + page transitions
│           ├── config/
│           │   ├── ConfigAppearance.qml    # settings: scale, opacity, animations
│           │   └── ConfigTiles.qml         # settings: which tiles, Stage Manager effect
│           ├── theme/
│           │   ├── qmldir
│           │   └── Tokens.qml    # singleton: sizes, colors, durations
│           ├── controls/         # reusable building blocks
│           │   ├── GlassTile.qml       # glass card + press/hover + reveal
│           │   ├── ToggleCircle.qml    # round on/off button
│           │   ├── ToggleRow.qml       # circle + title + subtitle (home grid)
│           │   ├── TahoeSlider.qml     # thick Tahoe-style slider
│           │   ├── IconButton.qml      # flat round icon button
│           │   ├── ListRow.qml         # detail page row (badge, text, spinner, buttons)
│           │   ├── PageFrame.qml       # detail page chrome (header, scroll, footer)
│           │   ├── PageHeader.qml      # back button + title (+ switch)
│           │   ├── SectionLabel.qml
│           │   └── FooterButton.qml
│           ├── backends/         # non-visual wrappers, one per feature
│           │   ├── Backends.qml        # creates and shares all backends
│           │   ├── Exec.qml            # one-shot shell command helper
│           │   ├── DesktopBackend.qml  # Stage Manager / Screen Mirroring (D-Bus)
│           │   ├── NetworkBackend.qml
│           │   ├── BluetoothBackend.qml
│           │   ├── KdeConnectBackend.qml
│           │   ├── MediaBackend.qml
│           │   ├── FocusBackend.qml
│           │   ├── DisplayBackend.qml
│           │   └── SoundBackend.qml
│           ├── tiles/
│           │   ├── ConnectivityTile.qml
│           │   ├── NowPlayingTile.qml
│           │   ├── FocusTile.qml
│           │   ├── IconTile.qml        # 1×1: Stage Manager, Screen Mirroring
│           │   └── SliderTile.qml      # 4×1: Display, Sound
│           ├── pages/
│           │   ├── HomePage.qml        # the tile grid
│           │   ├── WifiPage.qml
│           │   ├── BluetoothPage.qml
│           │   ├── AirDropPage.qml
│           │   ├── NowPlayingPage.qml
│           │   ├── FocusPage.qml
│           │   ├── DisplayPage.qml
│           │   └── SoundPage.qml
├── scripts/
│   ├── install.sh                # kpackagetool6 --install / --upgrade
│   ├── reload.sh                 # install + restart plasmashell
│   ├── preview.sh                # plasmoidviewer / plasmawindowed (panel untouched)
│   ├── lint.sh                   # qmllint every QML file
│   ├── screenshot.sh             # render the popup to PNG (dev; --demo for README images)
│   └── package.sh                # build a .plasmoid for the KDE Store
├── dev/demo/                     # neutral demo backends + cover art, screenshots only
├── docs/
│   ├── DESIGN.md
│   └── screenshots/              # README images (demo data)
├── README.md
└── LICENSE
```

**Backend ↔ tile separation**: tiles only read properties and call functions on a backend
(`backend.enabled`, `backend.toggle()`). A backend can be replaced — or stubbed with a plain
`QtObject` exposing the same properties — without touching the UI. (M0 was built entirely on
such mocks; they were removed as each real backend landed.)

---

## 7. Configuration (settings page)

- **Appearance** (done): scale (80–130%), tile opacity, animations on/off, staggered reveal.
- **Tiles** (done): show/hide each tile and the AirDrop row; choose what Stage Manager opens
  (Overview or Desktop Grid).
- **Panel icon** (planned): default icon (macOS-style toggles) or a custom icon.

---

## 8. Milestones

| #  | Scope                                                                | What you can try                          |
|----|----------------------------------------------------------------------|-------------------------------------------|
| M0 | Scaffold, scripts, tokens, GlassTile/ToggleCircle/TahoeSlider, HomePage on **mock data** | layout & motion in a preview window |
| M1 | Sound + Display (real sliders) + their detail pages                  | volume & brightness work                  |
| M2 | Connectivity: Wi-Fi, Bluetooth, KDE Connect + pages                  | toggles and network/device lists          |
| M3 | Focus + Now Playing                                                  | DND & media controls                      |
| M4 | Stage Manager + Screen Mirroring + tile settings                     | every default tile is real                |
| M5 | Polish: keyboard navigation, packaging, README screenshots (no translations) | ready for daily use / release   |

---

## 9. Implementation notes

### M1 — Sound & Display (done)
- **Sound** uses `org.kde.plasma.private.volume` (plasma-pa): `PreferredDevice.sink` for the main
  volume, `SinkModel` for the output picker, `SinkInputModel` (without *VirtualStream*) for per-app
  volume. Volume is limited to 0–100% (no boost above 100%, like macOS).
- **Display** uses `ScreenBrightnessControl` (`isSilent: true` → no OSD). The grid slider moves
  every monitor to the same percentage; the detail page has one slider per monitor. Brightness
  never goes below one hardware step, so the screen can never go fully black.
- **Dark Mode** switches the *color scheme* (not the Global Theme, which can also change the panel
  layout). The light/dark pair is detected from the active scheme: `XDark ↔ XLight / X`
  (e.g. `WhiteSurDark ↔ WhiteSur`, `BreezeDark ↔ BreezeLight`), falling back to Breeze.
- **Night Light**: when enabled in System Settings, the toggle suspends/resumes it
  (`NightLightInhibitor`, same as the built-in applet). When it is not set up, the toggle opens
  the Night Light settings.
- Every detail page uses `controls/PageFrame.qml` (header, scrolling body, "… Settings" footer).

### M2 — Wi-Fi, Bluetooth, AirDrop (done)
- **Optional backends**: `Backends.qml` creates the system backends with `Qt.createComponent`.
  If a QML module is missing (plasma-nm, bluedevil, kdeconnect), that backend is `null`, the
  related tile/row is hidden and everything else keeps working.
- **Wi-Fi** (`org.kde.plasma.networkmanagement`): `AppletProxyModel` (same ordering as the
  built-in applet) filtered to Wi-Fi only. Saved, open and enterprise networks are activated
  directly through NetworkManager; new WPA/WEP networks show an inline password field. Scans run
  when the popup opens and every 10 seconds while the Wi-Fi page is open. The `SecurityType` enum
  values are not numbered in header order — always use `PlasmaNM.Enums.*`, never raw numbers.
- **Bluetooth** (`org.kde.bluezqt` + `SharedDevicesStateProxyModel`): connecting/disconnecting
  state is shared with the built-in applet. On/off follows the built-in applet's sequence
  (rfkill, then adapters). The page lists paired devices with connected ones first, using two
  Repeaters rather than a proxy model — a `KSortFilterProxyModel` on top of this singleton causes
  a binding loop.
- **AirDrop** (`org.kde.kdeconnect`): KDE Connect has no global switch, so the tile's circle opens
  the device list. The tile shows "on" when a paired device is reachable
  (`status`: 1 = paired, 2 = reachable). Files are sent through a `FileDialog` (kept in the backend
  so it survives the popup closing) and `kdeconnect-cli --share`; a "ring" button finds a phone.

### M3 — Focus & Now Playing (done)
- **Focus** (`org.kde.notificationmanager.Settings`, `live: true`): the same Do Not Disturb state
  as the built-in notifications applet. "On" covers timed DND, inhibition requested by apps, and
  mirrored-screen/fullscreen inhibition (when enabled in settings). Quick durations: 1 hour, until
  this evening (18:00, only offered before 18:00), until tomorrow morning (08:00), until turned off
  (one year ahead, the built-in applet's convention). Turning it off uses the same steps as the
  built-in applet.
- **Now Playing** (`org.kde.plasma.private.mpris.Mpris2Model`): row 0 is the automatic player
  picker (*multiplexer*) and is hidden from the player list. MPRIS does not push the playback
  position, so it is polled every second only while the page is open and a track is playing.
  Seeking sets `player.position`. Previous/next are dimmed when the player does not support them.
- Every toggle on a detail page uses `ListRow` (accent badge = on) so sizes and the left edge
  match across pages; `ToggleRow` is only used on the home grid.
- `scripts/screenshot.sh` discards captures that are not the preview window (spectacle grabs the
  active window; if focus moved to another app, nothing is saved).

### M4 — Stage Manager, Screen Mirroring, tile settings (done)
- **DesktopBackend** calls D-Bus directly from QML through `org.kde.plasma.workspace.dbus`
  (`SessionBus.asyncCall`), no `qdbus` binary needed:
  - Stage Manager → `org.kde.kglobalaccel /component/kwin invokeShortcut("Overview" | "Grid View")`.
  - Screen Mirroring → `org.kde.kscreen.osdService showActionSelector()` (the Meta+P picker).
  - Both close the popup first so the effect or picker is not covered by it.
- **Night Light** state now comes from `DBus.Properties` on `org.kde.KWin.NightLight` (live), replacing
  the earlier `qdbus6` reads.
- **Tile settings**: each tile can be hidden (`Tiles` config page). `HomePage` packs the visible tiles
  in their default order into the first free slot of the 4-column grid; tiles whose backend is
  missing are treated as hidden. A gap can only remain where no remaining tile fits. The popup
  height follows the number of rows used, with a minimum of 4 rows so detail pages keep room.
- `mock/` is gone: every tile is backed by the real system.

### M5 — Polish (done)
- **Keyboard**: rows, toggles, sliders, buttons and footer links are all focusable. The visible
  page takes focus when the popup opens or a page is pushed/popped, so Tab always starts inside
  it. Toggles in the grid use Space = toggle, Enter = detail page; sliders use Enter = detail page.
- **Fixed popup canvas**: the `StackView` is exactly `popupWidth × popupHeight`, top-left, so a
  larger preview window renders the same as the real popup.
- **Screenshots**: `scripts/screenshot.sh` injects a hook into the installed copy that renders the
  popup with `grabToImage` — exact popup size, no window manager involved, and it can never
  capture another application. `--demo` swaps in `dev/demo/Backends.qml` (made-up data) so README
  images contain no personal network, device or media names.
- **Packaging**: `scripts/package.sh` zips `package/` into a `.plasmoid` (verified to install with
  `kpackagetool6 -i`; contains no dev or demo files).
- No translations by decision; the Indonesian metadata description was removed.

---

## 10. Open decisions

1. `cell` size 70px vs 64px — decide after seeing it in the real panel.
2. Connectivity row clicks follow macOS (circle = toggle, label = detail page).
3. Final plugin ID before publishing to the KDE Store.
