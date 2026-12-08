# PLAN: ApotekDarurat (nama kerja)

Versi 0.2 | 8 Desember 2026 | Dokumen ini berubah hampir tiap hari. Dokumen lain jarang berubah.

Acuan: `PRD.md` (apa), `DESIGN.md` (tampilan), `ARCHITECTURE.md` (susunan kode), `AGENTS.md` (aturan agen).

## 1. Cara kerja per slice

1. Lu menunjuk satu slice dan menempelkan perintah dari bagian 2.
2. Agen memberi **rencana**. Lu baca dan setujui. Belum ada kode.
3. Agen mengerjakan **hanya** slice itu, hanya di file yang diizinkan.
4. Agen melaporkan file yang diubah dan cara mengujinya.
5. Lu menguji di HP (atau `flutter test`) memakai kriteria selesai slice.
6. Lu menulis **tiga kalimat catatan** dengan kata-kata sendiri.
7. Lu yang melakukan commit. Baru slice berikutnya.

**Gerbang:** slice berikutnya tidak dimulai sebelum kotak "Validasi" slice sebelumnya dicentang.

Ukuran slice: S (kecil), M (sedang), L (besar). Perkiraan hari di bagian 4 dihitung ulang setelah S0 dan S1 selesai, karena kecepatan belajar lu belum diketahui.

## 2. Perintah standar untuk agen

> Baca `PRD.md`, `DESIGN.md`, `ARCHITECTURE.md`, `AGENTS.md`. Kerjakan HANYA slice [S?] dari `PLAN.md`.
> Beri rencana singkat dulu dan tunggu persetujuan saya sebelum menulis kode.
> Ubah hanya file yang tertulis di slice itu. Bila spek saling bertentangan atau kurang jelas, berhenti dan tanyakan.
> Setelah selesai, laporkan file yang diubah, cara menguji di HP, dan hal yang belum dikerjakan.

## 3. Prasyarat

- [ ] Font Atkinson Hyperlegible (400 dan 700) diunduh dari Google Fonts dan disimpan di `assets/fonts` (dikerjakan lu sendiri).
- [ ] Repository GitHub dan commit awal sudah ada.
- [ ] Slice S2 hanya butuh contoh data kecil, jadi paket data D1 sampai D3 (bagian 5) tidak menahan S0 sampai S2.

## 4. Slice

### S0. Kerangka (M)

**Tujuan:** aplikasi berjalan dengan tema, font, dan tiga layar kosong yang bisa berpindah.
**Fitur:** dasar F10.
**Boleh diubah:** `pubspec.yaml` (hanya font dan folder assets), `lib/main.dart`, `lib/app.dart`, `lib/core/*`, `lib/ui/screens/*` (kerangka).
**Kriteria selesai:**
- Aplikasi jalan di HP, font Atkinson Hyperlegible terlihat.
- Tema terang dan gelap mengikuti pengaturan HP, warna sesuai token `DESIGN.md` bagian 3.
- Beranda, Hasil, dan Detail bisa dibuka berurutan dan kembali.
- `flutter analyze` tanpa error.

- [ ] Validasi di HP  Catatan: ______  Commit: ______

### S1. Model domain (M)

**Tujuan:** semua class domain beserta aturannya, diuji tanpa layar.
**Fitur:** dasar R1, R2, R3, R5, R6, R8.
**Boleh diubah:** `lib/domain/*`, `test/domain/*`.
**Kriteria selesai (`flutter test` hijau):**
- `OpeningHours.isOpenAt`: jam normal, 24 jam, dan jam melewati tengah malam (misalnya 18.00 sampai 02.00 saat 01.00 bernilai buka).
- `StockStatus.fromQuantity`: 0 habis, 1 sampai 5 terbatas, 6 ke atas tersedia.
- `Coordinate.distanceKmTo`: titik (0, 0) ke (0, 1) sekitar 111,2 km, toleransi 0,5.
- `StockEntry.isStale` benar di sekitar 24 jam. Jumlah negatif ditolak.
- `PrescriptionMedicine.canHaveSubstitute` salah, `OverTheCounterMedicine.canHaveSubstitute` benar.
- Tidak ada impor Flutter di `lib/domain`.

**Tulis sendiri (lu):** `StockStatus.fromQuantity`.
- [ ] Validasi (`flutter test`)  Catatan: ______  Commit: ______

### S2. Data dan jam (M)

**Tujuan:** data dari JSON termuat ke memori lewat antarmuka.
**Fitur:** dasar semua fitur, R8.
**Boleh diubah:** `lib/data/*`, `lib/services/app_clock.dart`, `assets/data/*`, `pubspec.yaml` (daftar assets), `test/data/*`.
**Kriteria selesai:**
- `JsonAssetDataSource` membaca tiga berkas JSON dan menghasilkan objek domain. Contoh kecil cukup (3 apotek, 4 obat, beberapa stok).
- `updatedAt` dihitung dari `AppClock.now()` dikurangi `updatedMinutesAgo`.
- `PharmacyRepository` memuat sekali dan menyimpan di memori.
- Uji dengan sumber data palsu lulus. Konsol menampilkan jumlah apotek, obat, dan stok.
- Berkas JSON hilang atau rusak menghasilkan galat yang bisa ditangkap, tidak membuat aplikasi mogok.

- [ ] Validasi  Catatan: ______  Commit: ______

### S3. Pencarian di Beranda (L)

**Tujuan:** pengguna mengetik atau mengetuk chip lalu berpindah ke Hasil dengan obat terpilih.
**Fitur:** F1, F13, R7.
**Boleh diubah:** `lib/services/text_matcher.dart`, `lib/services/medicine_search_service.dart`, `lib/controllers/medicine_search_controller.dart`, `lib/ui/screens/home_screen.dart`, `lib/ui/widgets/*` (komponen Beranda), `test/services/*`.
**Kriteria selesai:**
- Kolom cari terfokus otomatis saat Beranda terbuka.
- Mengetik "para" memunculkan saran yang memuat Paracetamol. Mengetik merek memunculkan merek itu.
- Huruf besar atau kecil tidak berpengaruh. "paracetmol" tetap memunculkan saran.
- Saran generik muncul sebagai satu baris per kelompok, saran merek per merek.
- Empat chip "Sering dicari" tampil. Mengetuk chip membuka Hasil dengan obat itu.
- Teks "Darurat medis? Telepon 112" dan "Mode demo: stok simulasi" tampil (tombol 112 belum berfungsi, dikerjakan di S6).
- Ketikan tanpa memilih saran tidak membuka Hasil.

**Tulis sendiri (lu):** aturan peringkat saran (misalnya yang diawali kata kunci tampil lebih dulu).
- [ ] Validasi di HP  Catatan: ______  Commit: ______

### S4. Lokasi (M)

**Tujuan:** posisi pengguna tersedia, dengan cadangan pilihan area manual.
**Fitur:** F2.
**Boleh diubah:** `pubspec.yaml` (tambah `geolocator`), konfigurasi Android sesuai dokumentasi package, `lib/services/location_provider.dart`, `lib/domain/area.dart`, `lib/controllers/location_controller.dart`, `lib/ui/widgets/*` (LocationChip, AreaSheet), `lib/ui/screens/home_screen.dart`.
**Kriteria selesai:**
- Izin diminta sekali saat pertama buka, didahului penjelasan satu kalimat.
- Izin diberikan: chip menampilkan "Lokasi Anda" dan koordinat HP dipakai.
- Izin ditolak atau GPS mati: panel area muncul. Memilih "Sanur" menjadikan chip "Sanur" dan memakai koordinat area itu.
- Aplikasi tidak mogok pada kedua kondisi. Koordinat tidak disimpan ke penyimpanan (R10).

Catatan: chip memakai kata "Lokasi Anda" untuk GPS, bukan nama area, karena nama area dari koordinat butuh layanan tambahan yang tidak ada di `ARCHITECTURE.md`.
- [ ] Validasi di HP (izin diberikan dan ditolak)  Catatan: ______  Commit: ______

### S5. Hasil pencarian (L)

**Tujuan:** daftar apotek berstok, diurutkan, dengan kartu teratas.
**Fitur:** F3, F4, F7, R1, R2, R3, R4.
**Boleh diubah:** `lib/services/pharmacy_search_service.dart`, `lib/services/ranking_strategy.dart`, `lib/controllers/results_controller.dart`, `lib/controllers/results_state.dart` (Loading, Data, dan Empty dasar), `lib/ui/screens/results_screen.dart`, `lib/ui/widgets/*` (PharmacyHeroCard, PharmacyRow, StatusBadge, FilterChip, RadiusSheet), `test/services/*`.
**Kriteria selesai:**
- Hanya apotek berstok yang tampil. Stok 0 tidak tampil.
- Filter "Buka sekarang" aktif di awal. Mematikannya menampilkan apotek tutup dengan penanda "Tutup".
- Urutan jarak naik. Jarak sama: urut nama (diuji).
- Kartu teratas bertanda "Terdekat dan buka" dan memuat jarak, status, jam, waktu pembaruan. Baris lain tanpa kartu.
- Angka stok tidak tampil. Status memakai ikon, kata, dan warna.
- Radius default 5 km dan bisa diubah lewat panel.
- Tombol Telepon dan Navigasi sudah tampil di kartu teratas (belum berfungsi, dikerjakan di S6).
- Skenario demo A dan B berjalan.

**Tulis sendiri (lu):** pembanding urutan di `NearestFirstStrategy`.
- [ ] Validasi di HP (skenario A, B)  Catatan: ______  Commit: ______

### S6. Detail dan aksi (M)

**Tujuan:** Telepon, Navigasi, dan 112 benar-benar bekerja.
**Fitur:** F5, F12.
**Boleh diubah:** `pubspec.yaml` (tambah `url_launcher`), konfigurasi Android sesuai dokumentasi package, `lib/services/action_launcher.dart`, `lib/ui/screens/detail_screen.dart`, `lib/ui/screens/home_screen.dart` (tautan 112), `lib/ui/screens/results_screen.dart` (menghubungkan tombol), `lib/ui/widgets/*` (ActionButton, InfoBanner).
**Kriteria selesai:**
- Mengetuk baris atau badan kartu membuka Detail.
- Detail menampilkan status, obat, alamat, jam, jarak, dan disclaimer.
- Telepon membuka dialer dengan nomor apotek, tidak menelepon otomatis.
- Navigasi membuka Google Maps ke koordinat apotek.
- Tautan 112 di Beranda membuka dialer berisi 112, tidak menelepon otomatis.
- Tombol di Detail menempel di bawah layar.

- [ ] Validasi di HP (ketiganya)  Catatan: ______  Commit: ______

### S7. Kondisi khusus, pengganti, resep (L)

**Tujuan:** semua kondisi khusus dan skenario C.
**Fitur:** F6, F8, F9, R5, R6, R8.
**Boleh diubah:** `lib/services/substitute_service.dart`, `lib/controllers/results_state.dart` dan `results_controller.dart` (turunan sisanya), `lib/ui/widgets/*` (EmptyState, InfoBanner, lencana resep), `lib/ui/screens/*`, `test/services/*`.
**Kriteria selesai:**
- Hasil kosong menampilkan pesan, tombol "Cari sampai 10 km" (lalu 20 km), dan "Lihat obat pengganti".
- Pengganti hanya merek lain dalam kelompok yang sama (zat aktif, kekuatan, bentuk), hanya obat bebas. Obat resep tidak mendapat pengganti (diuji).
- Tanpa pengganti: pesan "Tidak ada obat pengganti di sekitar..." sesuai `DESIGN.md`.
- Obat resep memakai lencana "Perlu resep" dan peringatan di Hasil dan Detail.
- Stok lebih dari 24 jam menampilkan "Data lama, hubungi apotek".
- Obat tidak ditemukan, izin lokasi dibutuhkan, memuat, dan galat punya tampilan sendiri. `switch` atas `ResultsState` menangani semua turunan.
- Skenario demo C berjalan.

Catatan: `ARCHITECTURE.md` tidak memuat deteksi koneksi internet. Pesan "Tidak ada internet" di sini hanya tampil bila Navigasi gagal dibuka. Ini penyimpangan kecil dari `DESIGN.md`, dan lu bisa mengubahnya.
- [ ] Validasi di HP (skenario C dan tiap kondisi)  Catatan: ______  Commit: ______

### S8. Poles dan siap demo (M)

**Tujuan:** aplikasi stabil dan demo bisa diulang kapan saja.
**Fitur:** F10, F11, aksesibilitas.
**Boleh diubah:** `lib/services/app_clock.dart` (SimulatedClock), `lib/ui/*`, `assets/data/*`, `test/*`.
**Kriteria selesai:**
- Menekan lama nama aplikasi di Beranda membuka pengaturan jam simulasi. Mengatur 01.00 mengubah hasil filter buka.
- Tampilan gelap dan terang sama-sama benar di HP.
- Ukuran font sistem 200% tidak memecah tata letak.
- Label pembaca layar ada di tombol dan lencana.
- Data penuh (D1 sampai D3) terpasang dan `data_validation_test` lulus.
- Tiga skenario demo berjalan berturut-turut tanpa error, pada jam simulasi 01.00.
- `flutter analyze` dan `flutter test` bersih.

- [ ] Validasi di HP  Catatan: ______  Commit: ______

## 5. Paket data (dikerjakan lu bersama agen)

Format berkas ada di `ARCHITECTURE.md` bagian 8. Tiga paket ini bukan slice kode Flutter, tapi tetap memakai siklus yang sama: rencana, kerjakan, validasi, commit.

### D1. Snapshot OpenStreetMap (S)

**Tujuan:** `pharmacies.json` dari data nyata.
**Boleh diubah:** `tools/*` (skrip sekali pakai, di luar `lib`), `assets/data/pharmacies.json`.
**Kriteria selesai:**
- Satu kueri Overpass (`amenity=pharmacy`, area Denpasar dan Badung) dijalankan sekali. Hasil mentah disimpan di `tools/`.
- Nama semua apotek diganti nama fiktif ("Apotek Sehat 1" dan seterusnya). Koordinat tetap.
- Alamat, telepon, dan jam buka yang kosong di OSM diisi. Bila apotek OSM kurang dari sekitar 15, agen menambah titik buatan di koordinat masuk akal dan menandainya.
- 15 sampai 20 apotek. Minimal 3 apotek 24 jam dan minimal 2 apotek yang tutup sebelum jam 01.00.
- Penggunaan Overpass wajar: satu kueri, hasil disimpan, tidak diulang berkali-kali.

- [ ] Validasi  Catatan: ______  Commit: ______

### D2. Katalog obat (S)

**Boleh diubah:** `assets/data/medicines.json`.
**Kriteria selesai:**
- 10 sampai 12 produk. Mayoritas obat bebas, minimal 2 obat resep.
- Minimal satu kelompok (zat aktif, kekuatan, bentuk sama) berisi 3 merek.
- Empat obat bebas ditandai untuk chip "Sering dicari".

- [ ] Validasi  Catatan: ______  Commit: ______

### D3. Stok dan uji data (M)

**Boleh diubah:** `assets/data/stock.json`, `test/data/data_validation_test.dart`.
**Kriteria selesai (uji otomatis `flutter test`):**
- Skenario A: parasetamol tersedia di apotek terdekat dari titik demo yang buka 24 jam.
- Skenario B: satu obat bernilai 0 di apotek terdekat, tersedia di apotek berikutnya.
- Skenario C: satu merek bernilai 0 di semua apotek dalam 5 km dari titik demo, sementara merek lain dalam kelompok sama tersedia.
- Minimal satu apotek tutup pada jam 01.00.
- Minimal satu stok bernilai 1 sampai 5.
- Minimal satu stok dengan `updatedMinutesAgo` lebih dari 1440.
- Tidak ada stok negatif. Semua `pharmacyId` dan `medicineId` merujuk ke data yang ada.

**Tulis sendiri (lu):** tentukan titik demo (koordinat Sanur atau tempat lain) dan baca ulang tiga skenario di data untuk memastikan masuk akal.
- [ ] Validasi  Catatan: ______  Commit: ______

## 6. Jadwal perkiraan (hitung ulang setelah S0 dan S1)

| Hari | Fokus |
| --- | --- |
| 1 | Dokumen final, prasyarat, S0, S1 |
| 2 | S2, D2 |
| 3 | S3, D1 |
| 4 | S4, S5, D3 |
| 5 | S6, S7 |
| 6 | S8, uji di HP, bahan presentasi untuk tim presentasi |
| 7 | Cadangan dan latihan demo |

Pengerjaan sendirian, jadi jadwal ini padat. Bila terlambat, urutan yang dikorbankan lebih dulu: F11 (simulasi jam), lalu bagian aksesibilitas di S8, lalu filter radius di S5, lalu pengurangan data (misalnya 12 apotek, 8 obat). Inti yang tidak boleh dikorbankan: S0 sampai S6.

## 7. Catatan harian

Tulis di sini: tanggal, slice, hambatan, keputusan.
