# KdeControlPanelTahoe

A KDE Plasma 6 panel plasmoid in the style of the **macOS Tahoe Control Center**:
Wi-Fi, Bluetooth, AirDrop (KDE Connect), Now Playing, Focus, Stage Manager,
Screen Mirroring, Display and Sound — with smooth motion and a tidy grid.

> Status: **M3** — Wi-Fi, Bluetooth, AirDrop (KDE Connect), Now Playing, Focus, Sound and Display
> control the real system. Stage Manager and Screen Mirroring are still **mocked**.
> See [docs/DESIGN.md](docs/DESIGN.md) for the design and milestones.

## Requirements

- KDE Plasma 6.0+ (developed on 6.6)
- Optional: `plasma-sdk` (for `plasmoidviewer`)
- Optional, per feature: plasma-nm (Wi-Fi), bluedevil (Bluetooth), KDE Connect (AirDrop).
  A missing package only hides its tile.

## Development

```bash
scripts/preview.sh               # open in its own window, the panel is untouched
scripts/install.sh               # install / upgrade into ~/.local/share/plasma/plasmoids
scripts/reload.sh                # install + restart plasmashell (to see changes in the panel)
scripts/lint.sh                  # run qmllint on every QML file
scripts/screenshot.sh [page]     # screenshot the preview into build/ (home, sound, display, wifi, …)
scripts/package.sh               # build build/KdeControlPanelTahoe-<version>.plasmoid
```

After the first install: right-click the panel → *Add Widgets…* → search for **Control Panel Tahoe**.

## Layout

- `package/contents/ui/theme/Tokens.qml` — every size, color and animation duration.
- `package/contents/ui/controls/` — building blocks (GlassTile, ToggleCircle, TahoeSlider, …).
- `package/contents/ui/tiles/` — tiles on the home grid.
- `package/contents/ui/pages/` — the home grid and the detail pages.
- `package/contents/ui/backends/` — one backend per feature, plus `Backends.qml` which creates them.
  System backends load optionally: if a package is missing (e.g. KDE Connect) its tile is hidden
  and the plasmoid keeps working. Features not implemented yet use `mock/`.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
