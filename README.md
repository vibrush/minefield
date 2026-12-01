# Minefield

Game duel lokal dua pemain berbasis Minesweeper yang dibangun dengan Godot 4, GDScript, dan GLSL shader untuk tugas mata kuliah Komputer Grafis.

Dua pemain bertanding secara bersamaan di satu laptop dan satu keyboard dalam satu papan ranjau bersama. Setiap pemain hanya melihat area 3x3 di sekitar karakternya melalui tampilan split-screen dan kabut (*fog of war*) yang terpisah. Pemain harus membuka petak aman untuk membaca petunjuk angka, menandai dugaan ranjau menggunakan bendera, menghindari ledakan agar tiga nyawanya tidak habis, lalu mengakhiri pertandingan dengan jumlah bendera benar terbanyak saat waktu berakhir.

## Identitas Proyek

- **Mata Kuliah**: Komputer Grafis
- **Institusi**: Fakultas Ilmu Komputer (FILKOM), Universitas Brawijaya (2026)
- **Dosen Pengampu**: Agi Putra Kharisma, S.T., M.T
- **Nama Kelompok**: KAIRI MINANG

### Anggota Kelompok

| No | Nama | NIM |
|---:|---|---|
| 1 | Ihya' Ulumuddin | 245150201111024 |
| 2 | Muhammad Fatih Alhakim | 245150200111047 |
| 3 | Fathan Rafif Ryansyah | 245150207111062 |
| 4 | Daffi Ramadian | 245150200111040 |

## Fitur Utama

- **Local 2P Split-Screen**: Dua pemain bergerak dan berinteraksi serentak pada satu arena menggunakan satu keyboard.
- **Demo Tutorial Visual di Menu**: Panduan bertahap 5 langkah dengan papan pixel-art teranimasi di menu utama agar pemain baru memahami kontrol tap-vs-hold, deduksi angka, penandaan bendera, kabut 3x3, dan aturan Mode Classic sebelum bermain.
- **Fog of War & Memori Eksplorasi Terpisah**: Petak aman yang pernah dibuka tetap tersimpan di memori masing-masing pemain, sedangkan lokasi ranjau yang sempat terlihat akan kembali tersembunyi setelah keluar dari jarak pandang 3x3.
- **Skor Tersembunyi Selama Pertandingan**: HUD hanya menampilkan jumlah bendera yang sudah terpasang (`PLACED`) dan sisa bendera (`LEFT`). Skor asli baru dibuka saat waktu habis di layar hasil agar pemain tidak bisa menebak posisi ranjau secara *brute-force*.
- **Sistem Eliminasi & Respawn**: Kehabisan 3 nyawa menghapus seluruh bendera milik pemain, menonaktifkan pemain selama 3 detik, lalu melakukan respawn di petak aman yang berjarak minimal 50% lebar arena dari lawan dengan 1 *reveal shield*.

## Implementasi Konsep Komputer Grafis

Proyek ini menerapkan beberapa teknik grafika komputer 2D di Godot 4 (`gl_compatibility`):

1. **Dual Viewport & Split-Screen Camera**: Dua `SubViewport` dan dua `Camera2D` independen merender satu model papan bersama dengan kamera yang mengikuti masing-masing pemain secara halus.
2. **Custom GLSL Fragment Shaders**:
   - `shaders/fog_of_war.gdshader`: Mengubah mask visibilitas per-tile menjadi bayangan lembut menggunakan *9-tap weighted blur* yang dipadukan dengan *Fractional Brownian Motion (FBM)* 4-oktaf untuk efek asap dinamis.
   - `shaders/menu_background.gdshader`: Menghasilkan kabut FBM 5-oktaf, pencahayaan radial lembut, dan *vignette* atmosferik secara *real-time* di layar menu utama.
3. **Pixel-Art Rendering & Tileset Mapping**: Memakai *nearest-neighbor filtering* (`TEXTURE_FILTER_NEAREST`), pemetaan region tileset deterministik untuk variasi rumput, petak batu aman, dinding pembatas arena, serta sprite empat arah karakter.
4. **Geometri 2D Prosedural & Animasi**: Interpolasi posisi visual eksponensial saat berpindah petak, bendera berkibar berbasis fungsi sinus, highlight target berdenyut, efek ledakan prosedural (`ExplosionEffect`), *camera shake*, dan *damage flash*.

## Kontrol Permainan

| Aksi | Player 1 (Kiri) | Player 2 (Kanan) |
|---|---|---|
| Menghadap / jalan ke atas | `W` | `Panah Atas` |
| Menghadap / jalan ke kiri | `A` | `Panah Kiri` |
| Menghadap / jalan ke bawah | `S` | `Panah Bawah` |
| Menghadap / jalan ke kanan | `D` | `Panah Kanan` |
| Buka petak di depan (Reveal) | `Q` | `.` |
| Pasang / cabut bendera (Flag) | `E` | `/` |
| Jeda / lanjutkan permainan | `Esc` | `Esc` |

Menekan tombol arah satu kali hanya mengubah arah hadap karakter. Menahan tombol arah selama 0,18 detik membuat karakter melangkah di grid dengan kecepatan 2 petak per detik.

## Aturan Main

1. Kedua pemain berada di satu papan ranjau yang sama, tetapi setiap pemain memiliki penglihatan 3x3 dan catatan eksplorasi sendiri.
2. Aksi buka petak (`Reveal`) dan pasang bendera (`Flag`) selalu menyasar tepat satu petak di depan arah hadap karakter.
3. Membuka petak kosong (`0` ranjau di sekitar) otomatis membuka seluruh area kosong yang terhubung hingga petak berangka. Petak berbendera tidak ikut terbuka otomatis.
4. Membuka atau menginjak petak ranjau yang belum diberi bendera mengurangi 1 nyawa. Petak ranjau yang sudah diberi bendera aman untuk dilewati tanpa menghapus benderanya.
5. Bendera hanya bisa dipasang pada petak yang belum dibuka oleh pemain tersebut, tidak bisa ditumpuk, dan hanya bisa dicabut oleh pemiliknya. Bendera lawan hanya terlihat jika masuk dalam jarak pandang 3x3.
6. Dua pemain tidak dapat menempati petak yang sama atau bertukar posisi secara bersamaan.
7. Jika nyawa mencapai 0, seluruh bendera milik pemain tersebut langsung dihapus dari papan. Setelah 3 detik, pemain respawn dengan 3 nyawa, stok bendera penuh, dan 1 *reveal shield* (menahan satu ledakan akibat aksi `Reveal`, tidak berlaku untuk menginjak ranjau).
8. Pertandingan selesai tepat saat timer mencapai `00:00`. Setiap bendera yang berada di atas ranjau asli bernilai 1 poin. Pemain dengan poin tertinggi menang; poin sama berakhir seri (*Draw*).

## Profil Tingkat Kesulitan

| Tingkat | Ukuran Grid | Jumlah Ranjau | Bendera / Pemain | Durasi |
|---|---:|---:|---:|---:|
| Easy | 10 x 10 | 12 | 12 | 3:00 |
| Medium | 16 x 16 | 40 | 40 | 5:00 |
| Hard | 20 x 24 | 90 | 90 | 8:00 |

Format ukuran grid dibaca sebagai `kolom x baris` (Hard memiliki lebar 20 petak dan tinggi 24 petak).

## Kebutuhan Sistem & Cara Menjalankan

### Menjalankan dari Executable (Paket Rilis)

Jalankan langsung file executable (`Minefield.exe` pada Windows) bersama file `.pck` di folder yang sama, tanpa perlu menginstal Godot.

### Menjalankan dari Source Code (Godot Editor)

- **Engine**: Godot 4.7 atau lebih baru (diuji pada `4.7.1.stable` dan `4.7.2.stable`).
- **Platform**: Windows, Linux, atau macOS dengan keyboard.
- **Plugin Eksternal**: Tidak ada.

Buka `project.godot` melalui Godot Editor lalu tekan **F5**, atau jalankan lewat terminal:

```powershell
& "C:\Program Files\Godot\Godot.exe" --path .
```

Scene utama proyek adalah `res://scenes/main/main_menu.tscn`.

## Pengujian Otomatis

Pengujian papan dan perhitungan angka:

```powershell
& "C:\Program Files\Godot\Godot.exe" --headless --path . --script res://tests/test_board.gd
```

Pengujian aturan main, fog of war, cascade, bendera, nyawa, respawn, dan tabrakan:

```powershell
& "C:\Program Files\Godot\Godot.exe" --headless --path . --script res://tests/test_rules.gd
```

Pengujian integrasi penuh scene permainan:

```powershell
& "C:\Program Files\Godot\Godot.exe" --headless --path . res://tests/test_game.tscn
```

Pengambilan screenshot visual QA (disimpan ke `%TEMP%\minefield_captures`):

```powershell
& "C:\Program Files\Godot\Godot.exe" --path . res://tests/capture_screens.tscn
```

## Struktur Proyek

```text
scenes/
  game/arena.tscn              View arena per pemain (digunakan pada kedua viewport)
  game/game.tscn               Scene pertandingan split-screen beserta seluruh manager
  main/main_menu.tscn          Menu utama, pilih kesulitan, demo tutorial, dan kontrol
  ui/hud.tscn                  HUD bersama (bingkai split-screen, timer, overlay)
  ui/player_hud.tscn           Panel status per pemain
  ui/pause_menu.tscn           Overlay jeda
  ui/result_screen.tscn        Layar hasil akhir pertandingan
scripts/
  autoload/game_settings.gd    Penyimpanan profil kesulitan terpilih
  config/                      Konstanta game dan profil tingkat kesulitan
  core/                        Model papan, resolusi gerak grid, dan cascade reveal
  managers/                    Bomb, grid, fog, eksplorasi, bendera, nyawa, respawn,
                               skor, audio, dan alur pertandingan
  player/                      State pemain dan controller input keyboard
  ui/                          Menu, demo tutorial, render arena, HUD, efek, tema UI
shaders/                       Shader GLSL fog of war dan latar belakang menu
assets/
  audio/                       Efek suara dan BGM lokal (WAV)
  sprites/mafia/               Sprite karakter top-down 4 arah
  sprites/pixel_topdown/       Tileset lingkungan (rumput, lantai batu, dinding)
  ui/paper/                    Tekstur panel dan tombol bergaya kertas
tests/                         Skrip pengujian unit, integrasi, dan visual QA
```

## Aset & Kredit

- **Tileset Lingkungan**: *Pixel Art Top Down - Basic* oleh Cainos (`https://cainos.itch.io/pixel-art-top-down-basic`) pada `assets/sprites/pixel_topdown/`.
- **Tema UI**: *Paper UI Pack* pada `assets/ui/paper/`.
- **Sprite Karakter**: *Mafia Top-Down Sprites* pada `assets/sprites/mafia/`.
- **Audio**: Efek suara interaksi (`reveal`, `flag`, `explosion`, `damage`, `protected`, `respawn`, `victory`, `denied`, `click`) serta musik latar (`bgm_menu`, `bgm_gameplay`, `bgm_finish`) dalam format WAV di `assets/audio/`.
- **Shader & Efek Visual**: Ditulis langsung dalam proyek menggunakan Godot CanvasItem GLSL shader dan Canvas2D API.

## Catatan Penggunaan AI

Kelompok KAIRI MINANG menggunakan kecerdasan buatan (AI) secara selektif sebagai alat bantu eksplorasi ide, audit kode, perancangan antarmuka, dan penyuntingan dokumentasi. Seluruh keputusan teknis, implementasi kode, dan verifikasi hasil akhir ditinjau dan dipertanggungjawabkan penuh oleh seluruh anggota kelompok.
