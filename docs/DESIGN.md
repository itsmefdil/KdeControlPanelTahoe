# KdeControlPanelTahoe — Rancangan

Plasmoid panel untuk KDE Plasma 6 yang meniru **Control Center macOS Tahoe (26)**:
tile berbentuk modul kaca, toggle bulat, slider lebar, dan halaman detail yang
terbuka di dalam popup. Fokus utama: **smooth** (animasi konsisten, tanpa stutter)
dan **rapi** (satu sistem grid, spacing dan radius seragam).

- Target: Plasma 6.6+, Qt 6, KF6
- Plugin ID: `com.github.kdecontrolpaneltahoe` (sementara)
- Lisensi: GPL-3.0-or-later (sesuai ekosistem Plasma)
- Ditulis dari nol — tidak menyalin kode KDE Control Station

---

## 1. Layout tile (mengikuti default macOS Tahoe)

Grid 4 kolom. Setiap tile menempati 1×1, 2×1, 2×2, atau 4×1 sel.

```
┌─────────────────────┬─────────────────────┐
│ (●) Wi-Fi           │  ┌──────┐           │
│     NamaJaringan    │  │ art  │ Judul     │
│ (●) Bluetooth       │  └──────┘ Artis     │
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

| Tile macOS        | Ukuran | Padanan di KDE                                  | Klik ikon             | Klik area / panah → halaman detail          |
|-------------------|--------|-------------------------------------------------|-----------------------|---------------------------------------------|
| Wi-Fi             | 2×2*   | NetworkManager (`org.kde.plasma.networkmanagement`) | toggle wireless   | daftar jaringan, connect, password          |
| Bluetooth         | (grup) | BlueZ (`org.kde.bluezqt`)                       | toggle adapter        | daftar device, connect/disconnect           |
| AirDrop           | (grup) | KDE Connect (`org.kde.kdeconnect`)              | toggle discoverable** | device terpair, kirim file                  |
| Now Playing       | 2×2    | MPRIS (`org.kde.plasma.private.mpris`)          | play/pause/next/prev  | pilih player, seek                          |
| Focus             | 2×1    | Do Not Disturb (`org.kde.notificationmanager`)  | toggle DND            | DND 1 jam / sampai besok / sampai dimatikan |
| Stage Manager     | 1×1    | KWin Overview (invoke shortcut via D-Bus)       | buka Overview         | —                                           |
| Screen Mirroring  | 1×1    | KScreen OSD (`org.kde.kscreen.osdService`)      | buka pemilih layar    | —                                           |
| Display           | 4×1    | `org.kde.plasma.private.brightnesscontrolplugin` | geser brightness     | per-monitor, Night Light, Dark Mode         |
| Sound             | 4×1    | `org.kde.plasma.private.volume`                 | geser volume / mute   | output device, volume per aplikasi          |

\* Tile Connectivity adalah satu modul 2×2 yang berisi tiga baris (Wi-Fi, Bluetooth, AirDrop).
\** Jika KDE Connect tidak terpasang, baris AirDrop disembunyikan dan modul tetap rapi (2 baris, rata tengah).

Tile tambahan (bukan default Tahoe, bisa diaktifkan di config nanti): Battery, Keyboard Brightness,
Screenshot, Dark Mode terpisah, Night Light terpisah.

---

## 2. Design tokens

Semua ukuran diturunkan dari satu set token di `ui/theme/Tokens.qml` (singleton). Tidak ada angka
"ajaib" di komponen.

### Ukuran
| Token              | Nilai | Keterangan                                       |
|--------------------|-------|--------------------------------------------------|
| `cell`             | 70    | sisi satu sel grid                               |
| `gap`              | 10    | jarak antar tile (horizontal = vertikal)         |
| `padding`          | 6     | padding popup (dialog Plasma menambah margin sendiri) |
| `popupWidth`       | 4·cell + 3·gap + 2·padding = **322** |                   |
| `popupHeight`      | 5·cell + 4·gap + 2·padding = **402** |                   |
| `radiusModule`     | 24    | tile 2×1, 2×2, 4×1                               |
| `radiusSmall`      | cell/2 | tile 1×1 → lingkaran / kapsul                    |
| `toggleSize`       | 32    | tombol bulat di dalam modul                      |
| `sliderTrack`      | 26    | tinggi track slider (gaya Tahoe yang tebal)      |

Semua dikali `scale` dari konfigurasi (default 100%).

### Warna (mengikuti Plasma color scheme, otomatis light/dark)
| Token            | Dark                         | Light                         |
|------------------|------------------------------|-------------------------------|
| `tileBg`         | putih 10%                    | putih 55%                     |
| `tileBgHover`    | putih 14%                    | putih 70%                     |
| `tileBorder`     | putih 12% (1px, inner edge)  | hitam 6%                      |
| `toggleOff`      | putih 16%                    | hitam 8%                      |
| `toggleOn`       | `Kirigami.Theme.highlightColor` | sama                       |
| `iconOn`         | putih                        | putih                         |
| `textPrimary`    | `Kirigami.Theme.textColor`   | sama                          |
| `textSecondary`  | textColor 60%                | textColor 55%                 |

Efek kaca: latar belakang popup memakai blur KWin (`PlasmaCore.Dialog` background + tema Plasma).
Tile sendiri semi-transparan di atas blur itu. Plasma tidak bisa mem-blur per tile, jadi efek
"liquid glass" dibuat dengan transparansi + border tipis + highlight gradien di tepi atas.

### Tipografi
| Token        | Ukuran | Weight   |
|--------------|--------|----------|
| `titleSize`  | 13     | DemiBold |
| `subtitleSize` | 11   | Normal, warna `textSecondary` |
| `headerSize` | 15     | Bold (judul halaman detail) |

---

## 3. Motion (kunci "smooth")

| Token          | Durasi | Easing        | Dipakai untuk                                 |
|----------------|--------|---------------|-----------------------------------------------|
| `fast`         | 120ms  | OutCubic      | press feedback (scale 0.96), hover            |
| `normal`       | 220ms  | OutCubic      | perubahan warna toggle, ikon, nilai slider    |
| `page`         | 320ms  | OutQuint      | masuk/keluar halaman detail, resize popup     |

Aturan:
1. **Press**: tile mengecil ke 0.96 saat ditekan, kembali dengan `fast`.
2. **Toggle**: warna lingkaran *cross-fade* dari `toggleOff` → `toggleOn` (`ColorAnimation`), bukan lompat.
3. **Halaman detail**: `StackView` — halaman baru masuk dengan opacity 0→1 + scale 0.94→1;
   halaman lama fade 1→0 + scale 1→1.04. Ukuran popup **tetap** (tidak di-resize saat pindah
   halaman): me-resize window popup per frame di Wayland terlihat patah-patah, jadi daftar
   panjang di halaman detail di-scroll di dalam ukuran yang sama.
4. **Slider**: knob membesar sedikit saat di-drag; nilai yang berubah dari luar (mis. tombol volume
   keyboard) dianimasikan `normal`, nilai dari drag langsung mengikuti jari tanpa delay.
5. **Buka popup**: tile muncul dengan fade + naik 6px, stagger 15ms per tile (bisa dimatikan).
6. Menghormati setting global animasi: jika `Kirigami.Units.longDuration == 0`, semua durasi = 0.

---

## 4. Aturan performa

- **Tidak** memakai `Qt5Compat.GraphicalEffects` (DropShadow, FastBlur) maupun `layer.enabled` per tile.
- Bayangan/rounded memakai `Kirigami.ShadowedRectangle` (di-render shader, murah).
- Layout utama dimuat **sinkron** — tidak ada flash kosong saat popup dibuka.
- Halaman detail dimuat **lazy** (dibuat saat pertama di-push, lalu di-cache).
- Backend dibuat **sekali** di `main.qml` dan dibagi ke tile + halaman (tidak dobel model).
- Tidak ada polling `executable` DataSource; semua status lewat model/D-Bus yang reaktif.

---

## 5. Interaksi & aksesibilitas

- Klik lingkaran = toggle. Klik teks / area modul = buka halaman detail.
- Klik kanan / tekan lama pada tile = buka halaman detail juga.
- Scroll di atas slider = ubah nilai (step 5%).
- Keyboard: Tab / panah untuk berpindah tile, Space/Enter untuk toggle, `Esc` = kembali / tutup.
- Semua tile punya `Accessible.name` dan `Accessible.role`.
- i18n: `i18n()` di semua string; terjemahan awal **en** dan **id**.

---

## 6. Struktur project

```
KdeControlPanelTahoe/
├── package/                      # isi plasmoid (yang di-install)
│   ├── metadata.json
│   └── contents/
│       ├── config/
│       │   ├── main.xml          # skema config (scale, transparansi, tile on/off, animasi)
│       │   └── config.qml
│       └── ui/
│           ├── main.qml          # PlasmoidItem + instansiasi backend
│           ├── CompactRepresentation.qml   # ikon di panel
│           ├── FullRepresentation.qml      # StackView + animasi resize
│           ├── theme/
│           │   ├── qmldir
│           │   └── Tokens.qml    # singleton: ukuran, warna, durasi
│           ├── controls/         # komponen dasar yang bisa dipakai ulang
│           │   ├── GlassTile.qml       # kotak kaca + press/hover
│           │   ├── ToggleCircle.qml    # tombol bulat on/off
│           │   ├── ToggleRow.qml       # lingkaran + judul + subjudul
│           │   ├── TahoeSlider.qml     # slider tebal gaya Tahoe
│           │   └── PageHeader.qml      # judul + tombol kembali
│           ├── backends/         # wrapper non-visual, satu per fitur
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
│           │   ├── HomePage.qml        # grid tile
│           │   ├── DetailPage.qml      # halaman generik (M0), diganti per fitur mulai M1
│           │   ├── WifiPage.qml
│           │   ├── BluetoothPage.qml
│           │   ├── AirDropPage.qml
│           │   ├── NowPlayingPage.qml
│           │   ├── FocusPage.qml
│           │   ├── DisplayPage.qml
│           │   └── SoundPage.qml
│           └── mock/             # data palsu untuk desain di plasmoidviewer
├── scripts/
│   ├── install.sh                # kpackagetool6 --install / --upgrade
│   ├── reload.sh                 # restart plasmashell dengan aman
│   ├── preview.sh                # plasmoidviewer / plasmawindowed (tanpa ganggu panel)
│   ├── lint.sh                   # qmllint semua file QML
│   ├── screenshot.sh             # screenshot preview (dev)
│   └── package.sh                # buat .plasmoid untuk KDE Store
├── po/                           # terjemahan
├── docs/DESIGN.md
├── README.md
└── LICENSE
```

Pemisahan **backend ↔ tile**: tile hanya membaca properti dan memanggil fungsi backend
(`backend.enabled`, `backend.toggle()`), jadi tampilan bisa dikembangkan dengan `mock/`
tanpa perlu Wi-Fi/Bluetooth sungguhan, dan backend bisa diganti tanpa menyentuh UI.

---

## 7. Konfigurasi (halaman setting)

- **Appearance**: scale (80–130%), transparansi tile, animasi on/off, stagger saat buka.
- **Tiles**: tampil/sembunyikan tiap tile (default = semua tile Tahoe).
- **Panel icon**: ikon default (dua slider ala macOS) atau ikon kustom.

---

## 8. Milestone

| # | Isi                                                                 | Hasil yang bisa dicoba                    |
|---|---------------------------------------------------------------------|-------------------------------------------|
| M0 | Scaffold, script, Tokens, GlassTile/ToggleCircle/TahoeSlider, HomePage dengan **mock data** | layout & animasi bisa dinilai di `plasmoidviewer` |
| M1 | Sound + Display (slider nyata) + halaman detailnya                  | volume & brightness berfungsi             |
| M2 | Connectivity: Wi-Fi, Bluetooth, KDE Connect + halaman              | toggle & daftar jaringan/device           |
| M3 | Focus + Now Playing                                                 | DND & kontrol media                       |
| M4 | Stage Manager + Screen Mirroring + halaman konfigurasi             | semua tile default lengkap                |
| M5 | Polish: keyboard nav, i18n id/en, `package.sh`, README, screenshot | siap dipakai harian / rilis               |

---

## 9. Catatan implementasi

### M1 — Sound & Display (selesai)
- **Sound** memakai `org.kde.plasma.private.volume` (plasma-pa): `PreferredDevice.sink` untuk
  volume utama, `SinkModel` untuk pilihan output, `SinkInputModel` (tanpa *VirtualStream*) untuk
  volume per aplikasi. Volume dibatasi 0–100% (tanpa boost di atas 100%, seperti macOS).
- **Display** memakai `ScreenBrightnessControl` (`isSilent: true` → tanpa OSD). Slider di grid
  menggerakkan semua monitor ke persentase yang sama; halaman detail punya slider per monitor.
  Kecerahan minimum 1 langkah hardware supaya layar tidak pernah gelap total.
- **Dark Mode** mengganti *color scheme* (bukan Global Theme, karena Global Theme bisa ikut mengubah
  layout panel). Pasangan dideteksi otomatis dari scheme aktif: `XDark ↔ XLight / X`
  (mis. `WhiteSurDark ↔ WhiteSur`, `BreezeDark ↔ BreezeLight`), fallback ke Breeze.
- **Night Light**: kalau sudah diaktifkan di System Settings, toggle = tunda/lanjutkan
  (`NightLightInhibitor`, sama seperti applet bawaan). Kalau belum di-setup, toggle membuka
  pengaturan Night Light.
- Semua halaman detail memakai `controls/PageFrame.qml` (header, scroll, tombol "… Settings").

### M2 — Wi-Fi, Bluetooth, AirDrop (selesai)
- **Backend opsional**: `Backends.qml` membuat backend sistem dengan `Qt.createComponent`.
  Kalau modul QML-nya tidak ada (plasma-nm, bluedevil, kdeconnect), backend = `null`, tile/baris
  terkait disembunyikan dan sisanya tetap jalan.
- **Wi-Fi** (`org.kde.plasma.networkmanagement`): `AppletProxyModel` (urutan sama dengan applet
  bawaan) difilter ke Wi-Fi saja. Jaringan tersimpan/terbuka/enterprise langsung diaktifkan lewat
  NetworkManager; jaringan WPA/WEP baru memunculkan kolom password inline. Scan saat popup dibuka
  dan tiap 10 detik selama halaman Wi-Fi terbuka. Nilai enum `SecurityType` tidak berurutan seperti
  di header — selalu pakai `PlasmaNM.Enums.*`, jangan angka.
- **Bluetooth** (`org.kde.bluezqt` + `SharedDevicesStateProxyModel`): state connecting/disconnecting
  dibagi dengan applet bawaan. Urutan on/off sama dengan applet bawaan (rfkill lalu adapter).
  Halaman menampilkan perangkat terpasang: yang terhubung dulu (dua Repeater, bukan proxy model —
  `KSortFilterProxyModel` di atas singleton ini memicu binding loop).
- **AirDrop** (`org.kde.kdeconnect`): KDE Connect tidak punya saklar global, jadi lingkaran di tile
  membuka daftar perangkat. Tile "on" bila ada perangkat terpasang yang terjangkau
  (`status`: 1 = paired, 2 = reachable). Kirim file lewat `FileDialog` (disimpan di backend agar
  tidak hilang saat popup tertutup) + `kdeconnect-cli --share`; tombol "ring" untuk mencari HP.

### M3 — Focus & Now Playing (selesai)
- **Focus** (`org.kde.notificationmanager.Settings`, `live: true`): Do Not Disturb yang sama dengan
  applet notifikasi bawaan. Status "on" mencakup DND berwaktu, inhibisi dari aplikasi, dan
  layar mirror/fullscreen (bila diaktifkan di pengaturan). Durasi cepat: 1 jam, sampai sore
  (18:00, hanya sebelum jam 18), sampai besok pagi (08:00), sampai dimatikan (1 tahun ke depan,
  konvensi applet bawaan). Mematikan memakai langkah yang sama dengan applet bawaan.
- **Now Playing** (`org.kde.plasma.private.mpris.Mpris2Model`): baris 0 adalah pemilih otomatis
  (*multiplexer*), disembunyikan dari daftar player. Posisi lagu tidak di-push oleh MPRIS, jadi
  di-poll tiap detik hanya selama halaman terbuka dan lagu berjalan. Seek lewat
  `player.position`. Tombol prev/next redup bila player tidak mendukungnya.
- Semua toggle di halaman detail memakai `ListRow` (badge biru = on) supaya ukuran dan garis
  kiri sama di semua halaman; `ToggleRow` hanya dipakai di grid utama.
- `scripts/screenshot.sh` membuang hasil yang ukurannya bukan jendela preview (spectacle
  mengambil jendela aktif; kalau fokus pindah ke aplikasi lain, hasilnya tidak disimpan).

---

## 10. Keputusan yang masih terbuka

1. Ukuran `cell` 70px vs 64px. Ditentukan setelah M0 dengan melihat langsung di panel.
2. Klik baris di Connectivity: mengikuti macOS (klik lingkaran = toggle, klik teks = detail).
3. Stage Manager → KWin Overview. Alternatifnya Desktop Grid. Bisa dipilih di config.
4. Plugin ID final sebelum rilis ke KDE Store.
