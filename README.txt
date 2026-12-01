================================================================================
                                   MINEFIELD
             Duel Minesweeper Lokal 2 Pemain (Godot 4 & GDScript)
================================================================================

IDENTITAS PROYEK
----------------
Mata Kuliah    : Komputer Grafis
Institusi      : Fakultas Ilmu Komputer (FILKOM), Universitas Brawijaya (2026)
Dosen Pengampu : Agi Putra Kharisma, S.T., M.T
Kelompok       : KAIRI MINANG

Anggota Kelompok:
  1. Ihya' Ulumuddin          - 245150201111024
  2. Muhammad Fatih Alhakim   - 245150200111047
  3. Fathan Rafif Ryansyah    - 245150207111062
  4. Daffi Ramadian           - 245150200111040


RINGKASAN GAME
--------------
Minefield adalah game kompetitif lokal dua pemain pada satu komputer dan satu
keyboard. Kedua pemain berbagi satu arena ranjau melalui tampilan split-screen
dengan kabut (fog of war) 3x3 yang terpisah.

Pemain bergerak di atas grid, membuka petak aman untuk membaca angka petunjuk
jumlah ranjau di 8 petak sekitarnya, menandai dugaan ranjau dengan bendera,
dan menjaga 3 nyawanya tetap hidup. Saat waktu habis (00:00), skor asli dibuka
dan pemain dengan jumlah bendera benar terbanyak menjadi pemenang.


FITUR UTAMA
-----------
- Split-screen lokal 2 pemain di satu keyboard (P1 WASD + Q/E, P2 Panah + ./).
- Menu TUTORIAL dengan demo visual bertahap 5 langkah yang teranimasi agar
  pemain baru cepat memahami cara bermain Mode Classic.
- Fog of War 3x3 terpisah per pemain dengan memori eksplorasi (angka aman tetap
  diingat saat kembali; ranjau yang terbuka hilang dari ingatan jika menjauh).
- Skor asli disembunyikan selama pertandingan (HUD hanya menampilkan jumlah
  bendera terpasang dan sisa bendera) agar pemain tidak bisa brute-force ranjau.
- Sistem 3 nyawa: jika nyawa habis, seluruh bendera pemain dihapus, lalu pemain
  respawn setelah 3 detik di posisi aman dengan 1 reveal shield.


IMPLEMENTASI KONSEP KOMPUTER GRAFIS
-----------------------------------
1. Dual Viewport & Split-Screen Camera:
   Dua SubViewport dengan Camera2D terpisah merender satu papan bersama secara
   independen untuk masing-masing pemain.
2. Custom GLSL Fragment Shaders:
   - shaders/fog_of_war.gdshader: 9-tap soft-shadow blur mask dipadukan dengan
     Fractional Brownian Motion (FBM) 4-oktaf untuk asap kabut bergerak.
   - shaders/menu_background.gdshader: Kabut FBM 5-oktaf, pencahayaan radial,
     dan vignette atmosferik pada layar menu utama.
3. Pixel-Art Rendering & Tileset Mapping:
   Filtering nearest-neighbor, pemetaan region tileset rumput, lantai batu,
   dinding pembatas arena, serta sprite karakter 4 arah.
4. Animasi & Efek 2D Prosedural:
   Interpolasi langkah karakter eksponensial, bendera berkibar berbasis sinus,
   highlight target berdenyut, ExplosionEffect geometris, dan screen shake.


KONTROL PERMAINAN
-----------------
Aksi                         | Player 1 (Kiri) | Player 2 (Kanan)
-----------------------------|-----------------|------------------
Menghadap / Jalan Atas       | W               | Panah Atas
Menghadap / Jalan Kiri       | A               | Panah Kiri
Menghadap / Jalan Bawah      | S               | Panah Bawah
Menghadap / Jalan Kanan      | D               | Panah Kanan
Buka Petak di Depan (Reveal) | Q               | . (Titik)
Pasang / Cabut Bendera       | E               | / (Garis Miring)
Jeda / Lanjutkan (Pause)     | Esc             | Esc

Catatan kontrol:
- Ketuk tombol arah satu kali untuk mengubah arah hadap tanpa melangkah.
- Tahan tombol arah selama 0,18 detik untuk berjalan (2 petak per detik).


ATURAN MAIN & KONDISI MENANG
----------------------------
1. Aksi Reveal dan Flag selalu menyasar 1 petak tepat di depan arah hadap.
2. Membuka petak angka 0 otomatis membuka seluruh area kosong terhubung hingga
   batas petak berangka (cascade). Petak berbendera tidak terbuka otomatis.
3. Membuka atau menginjak ranjau tanpa bendera mengurangi 1 nyawa.
4. Petak ranjau yang sudah diberi bendera aman untuk dilewati.
5. Bendera hanya dapat dipasang pada petak yang belum dibuka dan hanya dapat
   dicabut oleh pemiliknya.
6. Dua pemain tidak bisa menempati petak yang sama secara bersamaan.
7. Nyawa 0 menghapus seluruh bendera milik pemain tersebut, lalu respawn dalam
   3 detik dengan 3 nyawa, stok bendera penuh, dan 1 reveal shield (hanya
   menahan kerusakan akibat Reveal ranjau, bukan menginjak ranjau).
8. Pertandingan selesai saat timer mencapai 00:00. Setiap bendera di atas
   ranjau asli bernilai 1 poin. Poin terbanyak menang; poin sama berarti Draw.


TINGKAT KESULITAN
-----------------
Tingkat | Grid (Kolom x Baris) | Ranjau | Bendera/Pemain | Durasi
--------|----------------------|--------|----------------|-------
Easy    | 10 x 10              | 12     | 12             | 03:00
Medium  | 16 x 16              | 40     | 40             | 05:00
Hard    | 20 x 24              | 90     | 90             | 08:00


CARA MENJALANKAN
----------------
Opsi 1 - Menjalankan Executable:
  Ekstrak paket executable dan jalankan file Minefield.exe (pastikan file .pck
  berada di folder yang sama).

Opsi 2 - Menjalankan Source Code di Godot:
  1. Siapkan Godot Engine 4.7 atau lebih baru (diuji pada 4.7.1 / 4.7.2).
  2. Ekstrak arsip source code dan buka file project.godot di Godot Editor.
  3. Tekan F5 untuk menjalankan scene utama (res://scenes/main/main_menu.tscn).
  Atau lewat terminal:
    Godot.exe --path .


PENGUJIAN OTOMATIS (HEADLESS)
-----------------------------
  Godot.exe --headless --path . --script res://tests/test_board.gd
  Godot.exe --headless --path . --script res://tests/test_rules.gd
  Godot.exe --headless --path . res://tests/test_game.tscn


ASET & KREDIT
-------------
- Environment Tileset : Pixel Art Top Down - Basic oleh Cainos
                        https://cainos.itch.io/pixel-art-top-down-basic
- UI Assets           : Paper UI Pack (assets/ui/paper/)
- Character Sprites   : Mafia Top-Down Sprites (assets/sprites/mafia/)
- Audio & BGM         : Efek suara & musik latar lokal WAV (assets/audio/)
- Shaders             : Custom GLSL shaders (shaders/)


DISCLAIMER PENGGUNAAN AI
------------------------
Kelompok KAIRI MINANG memanfaatkan AI secara selektif sebagai alat bantu
eksplorasi ide, audit kode, perancangan UI, dan penyusunan dokumentasi. Seluruh
keputusan teknis dan hasil akhir proyek ditinjau serta dipertanggungjawabkan
penuh oleh kelompok.
================================================================================
