# KdeControlPanelTahoe

Plasmoid panel untuk KDE Plasma 6 bergaya **Control Center macOS Tahoe**:
Wi-Fi, Bluetooth, AirDrop (KDE Connect), Now Playing, Focus, Stage Manager,
Screen Mirroring, Display, dan Sound — dengan animasi halus dan grid yang rapi.

> Status: **M3** — Wi-Fi, Bluetooth, AirDrop (KDE Connect), Now Playing, Focus, Sound & Display
> sudah mengontrol sistem sungguhan. Stage Manager & Screen Mirroring masih **mock**.
> Lihat [docs/DESIGN.md](docs/DESIGN.md) untuk rancangan dan milestone.

## Kebutuhan

- KDE Plasma 6.0+ (dikembangkan di 6.6)
- Opsional: `plasma-sdk` (untuk `plasmoidviewer`)

## Pengembangan

```bash
scripts/preview.sh   # buka di jendela terpisah, panel tidak tersentuh
scripts/install.sh   # install / upgrade ke ~/.local/share/plasma/plasmoids
scripts/reload.sh    # install + restart plasmashell (untuk melihat perubahan di panel)
scripts/lint.sh      # qmllint semua file QML
scripts/screenshot.sh [halaman]  # screenshot preview ke build/ (home, sound, display, wifi, …)
scripts/package.sh   # buat build/KdeControlPanelTahoe-<versi>.plasmoid
```

Setelah install pertama: klik kanan panel → *Add Widgets…* → cari **Control Panel Tahoe**.

## Struktur singkat

- `package/contents/ui/theme/Tokens.qml` — semua ukuran, warna, durasi animasi.
- `package/contents/ui/controls/` — komponen dasar (GlassTile, ToggleCircle, TahoeSlider, …).
- `package/contents/ui/tiles/` — tile di grid utama.
- `package/contents/ui/pages/` — grid utama dan halaman detail.
- `package/contents/ui/backends/` — backend asli per fitur dan `Backends.qml` yang membuatnya.
  Backend sistem dimuat opsional: kalau paketnya tidak ada (mis. KDE Connect), tile-nya
  disembunyikan, plugin tetap jalan. Fitur yang belum jadi memakai `mock/`.

## Lisensi

GPL-3.0-or-later. Lihat [LICENSE](LICENSE).
