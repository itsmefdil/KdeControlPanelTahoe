# KdeControlPanelTahoe

A KDE Plasma 6 panel plasmoid in the style of the **macOS Tahoe Control Center**:
Wi-Fi, Bluetooth, AirDrop (KDE Connect), Now Playing, Focus, Stage Manager,
Screen Mirroring, Display and Sound — with smooth motion and a tidy grid.

[![KDE Store](https://img.shields.io/badge/KDE%20Store-Control%20Panel%20Tahoe-1d99f3?logo=kde&logoColor=white)](https://store.kde.org/p/2383247)
[![Latest release](https://img.shields.io/github/v/release/itsmefdil/KdeControlPanelTahoe)](https://github.com/itsmefdil/KdeControlPanelTahoe/releases/latest)

![Home grid, Wi-Fi page and Now Playing page](docs/screenshots/overview.png)

<sub>Screenshots use made-up demo data (`scripts/screenshot.sh --demo`).</sub>

## Features

| Tile | Backed by | Detail page |
|------|-----------|-------------|
| Wi-Fi | NetworkManager (plasma-nm) | networks, connect, inline password, disconnect |
| Bluetooth | BlueZ (bluedevil) | paired devices, connect/disconnect, battery, pair new device |
| AirDrop | KDE Connect | reachable devices, send files, ring phone |
| Now Playing | MPRIS | artwork, seek bar, transport, player picker |
| Focus | Plasma Do Not Disturb | 1 hour / this evening / tomorrow morning / until off |
| Stage Manager | KWin Overview or Desktop Grid | — |
| Screen Mirroring | KScreen display picker (Meta+P) | — |
| Display | PowerDevil brightness, KWin Night Light | per-monitor brightness, Dark Mode, Night Light |
| Sound | PipeWire/PulseAudio (plasma-pa) | output device, per-app volume |

Every tile can be hidden in the settings; the remaining tiles are packed into the grid.
A tile whose system component is not installed is hidden automatically.

## Install

**From Plasma**: right-click the panel → *Add Widgets…* → *Get New Widgets…* →
*Download New Plasma Widgets* → search for **Control Panel Tahoe**
([KDE Store page](https://store.kde.org/p/2383247)).

**From GitHub**: download the `.plasmoid` from the [latest release](https://github.com/itsmefdil/KdeControlPanelTahoe/releases/latest)
and install it:

```bash
kpackagetool6 -t Plasma/Applet -i KdeControlPanelTahoe-*.plasmoid
```

Or build it yourself:

```bash
scripts/package.sh                                   # → build/KdeControlPanelTahoe-<version>.plasmoid
kpackagetool6 -t Plasma/Applet -i build/KdeControlPanelTahoe-*.plasmoid
```

Or from a checkout: `scripts/install.sh`. Then right-click the panel → *Add Widgets…* →
search for **Control Panel Tahoe** and drag it onto the panel.

Requirements: KDE Plasma 6.0+ (developed on 6.6). Optional per feature: plasma-nm (Wi-Fi),
bluedevil (Bluetooth), KDE Connect (AirDrop).

## Settings

- **Appearance** — scale (80–130%), panel icon size, tile opacity, animations, staggered reveal
  when opening.
- **Tiles** — show/hide each tile and the AirDrop row; Stage Manager opens Overview or Desktop Grid.

## Keyboard

| Key | Action |
|-----|--------|
| Tab / Shift+Tab | move between controls |
| Space | toggle (Wi-Fi, Bluetooth, Focus …) or press a button |
| Enter | open the detail page of the focused toggle or slider; activate rows and buttons |
| ← / → | change the focused slider |
| Esc | back to the grid; on the grid, close the popup |

## Development

```bash
scripts/preview.sh               # open in its own window, the panel is untouched
scripts/install.sh               # install / upgrade into ~/.local/share/plasma/plasmoids
scripts/reload.sh                # install + restart plasmashell (to see changes in the panel)
scripts/lint.sh                  # run qmllint on every QML file
scripts/screenshot.sh [page]     # render the popup into build/ (home, wifi, bluetooth, airdrop,
                                 #   nowplaying, focus, display, sound); --demo for README images
scripts/package.sh               # build build/KdeControlPanelTahoe-<version>.plasmoid
```

Releasing: bump `Version` in `package/metadata.json`, commit, then push a tag `v<version>`.
GitHub Actions builds the `.plasmoid` and attaches it to a GitHub Release. The KDE Store has no
upload API, so upload that file to store.kde.org by hand.

Layout:

- `package/contents/ui/theme/Tokens.qml` — every size, color and animation duration.
- `package/contents/ui/controls/` — building blocks (GlassTile, ToggleCircle, TahoeSlider, …).
- `package/contents/ui/tiles/` — tiles on the home grid.
- `package/contents/ui/pages/` — the home grid and the detail pages.
- `package/contents/ui/backends/` — one backend per feature, plus `Backends.qml` which creates them.
  System backends load optionally: if a package is missing its tile is hidden and the plasmoid
  keeps working.
- `dev/demo/` — neutral demo data used only for screenshots; never packaged.

See [docs/DESIGN.md](docs/DESIGN.md) for the design, motion rules and implementation notes.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
