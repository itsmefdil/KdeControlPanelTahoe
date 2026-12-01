# KDE Store listing

Material for the product page on the KDE Store:
**https://store.kde.org/p/2383247** (same product: https://www.opendesktop.org/p/2383247/).

| Field | Value |
|-------|-------|
| Product Name | Control Panel Tahoe |
| Category | the **Plasma 6** widgets/applets category (not Plasma 5) |
| Version | same as `Version` in `package/metadata.json` |
| Link to Source/Code | https://github.com/itsmefdil/KdeControlPanelTahoe |
| Original or Modification | Original |
| License | GPLv3 (or later) |
| Tags | plasma6, plasmoid, widget, panel, control center, quick settings, macos, tahoe, wifi, bluetooth, media |
| Product Logo | [`logo.png`](logo.png) (512×512) |
| Gallery Pictures | [`../screenshots/`](../screenshots/) in this order: `home`, `wifi`, `nowplaying`, `display`, `bluetooth` (demo data, regenerate with `scripts/screenshot.sh --demo <page>`) |
| File | the `.plasmoid` attached to the matching [GitHub Release](https://github.com/itsmefdil/KdeControlPanelTahoe/releases) |

The product description is in [`description.txt`](description.txt).

## Updating the listing

1. Release on GitHub (push a `v<version>` tag — see the main README).
2. On the product page → *Files*: upload the new `.plasmoid` and set its version.
3. Update the *Version* field under *Basics*.
