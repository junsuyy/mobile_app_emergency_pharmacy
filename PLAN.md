# PLAN: ApotekDarurat (nama kerja)

Versi 0.5 | 8 Desember 2026 | Dokumen ini berubah hampir tiap hari. Dokumen lain jarang berubah.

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

## 2b. Perintah revisi S0

Pakai ini untuk S0-rev (bagian 4). Isi bagian dalam kurung siku sebelum menempel. Commit S0 versi sekarang dulu sebagai titik kembali.

> Baca `PRD.md`, `DESIGN.md`, `ARCHITECTURE.md`, `AGENTS.md`, `PLAN.md`. Kerjakan HANYA slice S0-rev dari `PLAN.md`. Jangan mengerjakan S1.
> antislop active: [isi mode pilihan saya, sesuai pilihan yang ada di skill antislop]
> Perbaikan yang diminta:
> 1. Periksa tiga layar kerangka dengan antislop dan larangan visual `DESIGN.md` bagian 8. Perbaiki yang melanggar.
> 2. Tambah token warna `rute` (terang dan gelap) sesuai `DESIGN.md` bagian 3.
> 3. Pastikan tema terang dan gelap mengikuti pengaturan sistem dan keduanya benar. Bila ada yang salah, perbaiki.
> 4. Atur splash bawaan Android sesuai `DESIGN.md` bagian 4, tanpa package tambahan.
> 5. [tulis hal yang saya kurang suka, satu per satu, dan lampirkan screenshot]
> Beri rencana singkat dulu dan tunggu persetujuan saya. Ubah hanya file yang diizinkan di S0-rev. Bila butuh file lain, minta izin dan jelaskan alasannya.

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

### S0-rev. Revisi S0 (S)

**Tujuan:** merapikan hasil S0 sebelum S1. Bukan fitur baru.
**Fitur:** F10, token warna `rute`, larangan visual, splash.
**Boleh diubah:** `lib/main.dart`, `lib/app.dart`, `lib/core/*`, `lib/ui/screens/*` (kerangka), serta `android/app/src/main/res/*` dan `android/app/src/main/AndroidManifest.xml` (hanya untuk splash, ikuti dokumentasi resmi Flutter dan Android). `pubspec.yaml` tidak diubah.
**Kriteria selesai:**
- Lolos pemeriksaan antislop pada tiga layar kerangka dan larangan visual `DESIGN.md` bagian 8: tanpa gradien, bayangan, emoji sebagai ikon, kartu seragam bersusun, teks sambutan, bilah navigasi bawah.
- Token `rute` (terang dan gelap) ditambahkan di `app_colors.dart` dan `app_theme.dart`. Tidak ada kode warna di widget.
- Tema terang dan gelap sama-sama benar di HP dan berpindah mengikuti pengaturan sistem.
- Splash tampil sesuai `DESIGN.md` bagian 4 di mode terang dan gelap, tanpa package tambahan dan tanpa jeda buatan.
- Daftar perbaikan tambahan dari lu (dari screenshot) sudah dikerjakan dan dilaporkan satu per satu.
- `flutter analyze` tanpa error.

- [Done!] Validasi di HP (terang dan gelap)  Catatan: ______  Commit: ______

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
- [Done!] Validasi (`flutter test`)  Catatan: ______  Commit: S1 Done______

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

- [Done!] Validasi  Catatan: ______  Commit: S2 Done______

### S3. Pencarian di Beranda (L)

**Tujuan:** pengguna mengetik atau mengetuk chip lalu berpindah ke Hasil dengan obat terpilih.
**Fitur:** F1, F13, R7.
**Boleh diubah:** `lib/services/text_matcher.dart`, `lib/services/medicine_search_service.dart`, `lib/controllers/medicine_search_controller.dart`, `lib/ui/screens/home_screen.dart`, `lib/ui/widgets/*` (komponen Beranda), `test/services/*`.
**Kriteria selesai:**
- Kolom cari terfokus otomatis saat Beranda terbuka.
- Mengetik "para" memunculkan saran yang memuat Paracetamol. Mengetik merek memunculkan merek itu.
- Huruf besar atau kecil tidak berpengaruh. "paracetmol" tetap memunculkan saran.
- Saran generik muncul sebagai satu baris per kelompok, saran merek per merek.
- Delapan chip "Sering dicari" tampil (dibungkus ke baris berikutnya). Mengetuk chip membuka Hasil dengan obat itu.
- Teks "Darurat medis? Telepon 112" dan "Mode demo: stok simulasi" tampil (tombol 112 belum berfungsi, dikerjakan di S6).
- Ketikan tanpa memilih saran tidak membuka Hasil.

**Tulis sendiri (lu):** aturan peringkat saran (misalnya yang diawali kata kunci tampil lebih dulu).
- [Done!] Validasi di HP  Catatan: ______  Commit: S3 Done______

### S4. Lokasi (M)

**Tujuan:** posisi pengguna tersedia, dengan cadangan pilihan area manual.
**Fitur:** F2.
**Boleh diubah:** `pubspec.yaml` (tambah `geolocator`), konfigurasi Android sesuai dokumentasi package, `lib/services/location_provider.dart`, `lib/domain/area.dart`, `lib/core/app_rules.dart` (kotak batas Bali), `lib/controllers/location_controller.dart`, `lib/ui/widgets/*` (LocationChip, AreaSheet), `lib/ui/screens/home_screen.dart`.
**Kriteria selesai:**
- Izin diminta sekali saat pertama buka, didahului penjelasan satu kalimat.
- Izin diberikan: chip menampilkan "Lokasi Anda" dan koordinat HP dipakai.
- Izin ditolak atau GPS mati: panel area muncul. Memilih "Sanur" menjadikan chip "Sanur" dan memakai koordinat area itu.
- Panel area memuat 14 area (PRD F2), bisa digulir. Daftar tetap ada di class `Area`, bukan di JSON.
- Aplikasi tidak mogok pada kedua kondisi. Koordinat tidak disimpan ke penyimpanan (R10).

Catatan: chip memakai kata "Lokasi Anda" untuk GPS, bukan nama area, karena nama area dari koordinat butuh layanan tambahan yang tidak ada di `ARCHITECTURE.md`.
- [Done!] Validasi di HP (izin diberikan dan ditolak)  Catatan: ______  Commit: S4 Done______

### S5. Hasil pencarian (L)

**Tujuan:** daftar apotek berstok, diurutkan, dengan kartu teratas.
**Fitur:** F3, F4, F7, R1, R2, R3, R4.
**Boleh diubah:** `lib/services/pharmacy_search_service.dart`, `lib/services/ranking_strategy.dart`, `lib/controllers/results_controller.dart`, `lib/controllers/results_state.dart` (Loading, Data, dan Empty dasar), `lib/ui/screens/results_screen.dart`, `lib/ui/widgets/*` (PharmacyHeroCard, PharmacyRow, StatusBadge, FilterChip, RadiusSheet), `test/services/*`.
**Kriteria selesai:**
- Hanya apotek berstok yang tampil. Stok 0 tidak tampil.
- Filter "Buka sekarang" aktif di awal. Mematikannya menampilkan apotek tutup dengan penanda "Tutup".
- Urutan jarak naik. Jarak sama: urut nama (diuji).
- Kartu teratas bertanda "Terdekat dan buka" (atau "Terdekat" dengan penanda "Tutup" bila apotek itu tutup) dan memuat jarak, status, jam, waktu pembaruan. Baris lain tanpa kartu dan tanpa waktu pembaruan.
- Angka stok tidak tampil. Status memakai ikon, kata, dan warna.
- Radius default 5 km, bisa diubah lewat panel (5, 10, 20, 50 km).
- Tombol Telepon dan Navigasi sudah tampil di kartu teratas (belum berfungsi, dikerjakan di S6).
- Skenario demo A dan B berjalan.

**Tulis sendiri (lu):** pembanding urutan di `NearestFirstStrategy`.
- [Done!] Validasi di HP (skenario A, B)  Catatan: ______  Commit: S5 Done______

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

- [Done!] Validasi di HP (ketiganya)  Catatan: ______  Commit: S6 Done______

### S6b. Peta di Detail (M)

**Tujuan:** peta di layar Detail dengan pin apotek, posisi pengguna, dan garis merah putus-putus.
**Fitur:** F14.
**Boleh diubah:** `pubspec.yaml` (tambah `flutter_map` dan `latlong2`), konfigurasi Android sesuai dokumentasi package, `lib/services/route_provider.dart`, `lib/ui/widgets/*` (PharmacyMap), `lib/ui/screens/detail_screen.dart`, `lib/main.dart` (satu baris perakitan), `test/services/*`.
**Kriteria selesai:**
- Detail menampilkan peta ubin OSM dengan pin apotek, titik posisi Anda, dan garis putus-putus berwarna token `rute`.
- Keterangan di bawah peta: "Garis lurus, X km. Rute jalan: ketuk Navigasi." X sama dengan jarak di kartu.
- Tanpa internet, peta diganti pesan "Peta butuh internet. Alamat ada di atas." Aplikasi tidak mogok.
- Garis dan pin terbaca di tema terang dan gelap. Pin bukan emoji.
- Peta punya label pembaca layar yang menyebut jarak.
- Penanda peta, zoom awal, atribusi OpenStreetMap, dan teks jarak untuk lokasi manual sesuai `DESIGN.md` bagian 4.
- Tombol Telepon dan Navigasi tetap menempel di bawah layar. Isi layar bisa digulir.
- `StraightLineRouteProvider` diuji: mengembalikan dua titik.
- `flutter_map` dan `latlong2` hanya diimpor di `lib/ui`.

**Tulis sendiri (lu):** `RouteProvider` dan `StraightLineRouteProvider`.
- [Done!] Validasi di HP (internet hidup dan mati)  Catatan: ______  Commit: S6b Done______

### S6c. Rute jalan OSRM (S, opsional)

**Syarat mulai:** S0 sampai S8 sudah tervalidasi dan masih ada hari cadangan.
**Tujuan:** garis mengikuti jalan, dengan cadangan ke garis lurus.
**Fitur:** F15.
**Boleh diubah:** `lib/services/route_provider.dart` (tambah `OsrmRouteProvider`), `lib/main.dart` (satu baris), `lib/ui/widgets/*` (PharmacyMap, keterangan).
**Kriteria selesai:**
- Permintaan memakai `dart:io`, batas waktu 5 detik, satu permintaan tiap Detail dibuka.
- Layanan gagal atau lambat: kembali ke garis lurus dengan keterangan "Rute jalan tidak tersedia".
- Keterangan memuat dua jarak yang berbeda dan jelas: "0,8 km garis lurus, rute 1,2 km".
- Tidak ada perubahan di layar selain peta, bukti bahwa `RouteProvider` sudah memisahkan urusan.

- [ ] Validasi di HP (layanan hidup, mati, tanpa internet)  Catatan: ______  Commit: ______

### S7. Kondisi khusus, pengganti, resep (L)

**Tujuan:** semua kondisi khusus dan skenario C.
**Fitur:** F6, F8, F9, R5, R6, R8.
**Boleh diubah:** `lib/services/substitute_service.dart`, `lib/controllers/results_state.dart` dan `results_controller.dart` (turunan sisanya), `lib/ui/widgets/*` (EmptyState, InfoBanner, lencana resep), `lib/ui/screens/*`, `test/services/*`.
**Kriteria selesai:**
- Hasil kosong menampilkan pesan, tombol "Cari sampai 10 km" (lalu 20 km dan 50 km), dan "Lihat obat pengganti".
- Pengganti hanya merek lain dalam kelompok yang sama (zat aktif, kekuatan, bentuk), hanya obat bebas. Obat resep tidak mendapat pengganti (diuji).
- Tanpa pengganti: pesan "Tidak ada obat pengganti di sekitar..." sesuai `DESIGN.md`.
- Obat resep memakai lencana "Perlu resep" dan peringatan di Hasil dan Detail.
- Stok lebih dari 24 jam menampilkan "Data lama, hubungi apotek".
- Obat tidak ditemukan, izin lokasi dibutuhkan, memuat, dan galat punya tampilan sendiri. `switch` atas `ResultsState` menangani semua turunan.
- Posisi di luar Bali menampilkan "Layanan ini baru mencakup Bali. Pilih area untuk melanjutkan." (`ResultsOutsideCoverage`).
- Skenario demo C berjalan.

Catatan: aplikasi tidak mendeteksi koneksi internet. Bila Navigasi gagal dibuka, tampilkan "Navigasi tidak bisa dibuka. Periksa internet atau aplikasi peta Anda." sesuai `DESIGN.md`.
- [Done!] Validasi di HP (skenario C dan tiap kondisi)  Catatan: ______  Commit: S7 Done______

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

- [Done!] Validasi di HP  Catatan: ______  Commit: S8 Done______

## 5. Paket data (dikerjakan lu bersama agen)

Format berkas ada di `ARCHITECTURE.md` bagian 8. Tiga paket ini bukan slice kode Flutter, tapi tetap memakai siklus yang sama: rencana, kerjakan, validasi, commit.

### D1. Snapshot OpenStreetMap (S)

**Tujuan:** `pharmacies.json` dari data nyata.
**Boleh diubah:** `tools/*` (skrip sekali pakai, di luar `lib`), `assets/data/pharmacies.json`.
**Kriteria selesai:**
- Satu kueri Overpass (`amenity=pharmacy`, seluruh Bali) dijalankan sekali. Hasil mentah disimpan di `tools/`.
- Nama semua apotek diganti nama fiktif ("Apotek Sehat 1" dan seterusnya). Koordinat tetap.
- Alamat, telepon, dan jam buka yang kosong di OSM diisi. Bila apotek OSM di satu wilayah kurang dari 4, agen menambah titik buatan di dekat pusat kota wilayah itu dan menandainya (`isSynthetic: true`). Bila lebih dari 4, pilih 4 yang tersebar.
- 36 apotek: tepat 4 di tiap wilayah dari sembilan (Denpasar, Badung, Gianyar, Tabanan, Klungkung, Bangli, Karangasem, Buleleng, Jembrana). Tiap apotek punya `region` dan `isSynthetic`.
- Minimal 6 apotek 24 jam di wilayah berbeda dan minimal 4 apotek yang tutup sebelum jam 01.00.
- Penggunaan Overpass wajar: satu kueri, hasil disimpan, tidak diulang berkali-kali.

- [Done!] Validasi  Catatan: ______  Commit: D1 Done______

### D2. Katalog obat (S)

**Boleh diubah:** `assets/data/medicines.json`.
**Kriteria selesai:**
- 14 sampai 16 produk. Mayoritas obat bebas, minimal 2 obat resep.
- Minimal satu kelompok (zat aktif, kekuatan, bentuk sama) berisi 3 merek.
- Delapan obat bebas bertanda `isPopular: true` untuk chip "Sering dicari".

- [Done!]  Validasi  Catatan: ______  Commit: D2 Done______

### D3. Stok dan uji data (M)

**Boleh diubah:** `assets/data/stock.json`, `test/data/data_validation_test.dart`.
**Kriteria selesai (uji otomatis `flutter test`):**
- Skenario A: parasetamol tersedia di apotek terdekat dari titik demo yang buka 24 jam.
- Skenario B: satu obat bernilai 0 di apotek terdekat, tersedia di apotek berikutnya.
- Skenario C: satu merek bernilai 0 di semua apotek dalam 5 km dari titik demo, sementara merek lain dalam kelompok sama tersedia.
- Tiap wilayah punya tepat 4 apotek, dan tiap wilayah punya minimal 1 apotek yang buka pada jam 01.00 dengan Paracetamol berstatus Tersedia (skenario A dari area mana pun).
- Delapan obat bertanda `isPopular`, semuanya obat bebas.
- Minimal satu apotek tutup pada jam 01.00.
- Minimal satu stok bernilai 1 sampai 5.
- Minimal satu stok dengan `updatedMinutesAgo` lebih dari 1440.
- Tidak ada stok negatif. Semua `pharmacyId` dan `medicineId` merujuk ke data yang ada.

**Tulis sendiri (lu):** tentukan titik demo (koordinat Sanur atau tempat lain) dan baca ulang tiga skenario di data untuk memastikan masuk akal.
- [Done!] Validasi  Catatan: ______  Commit: D3 Done______

## 6. Jadwal perkiraan (hitung ulang setelah S0 dan S1)

| Hari | Fokus |
| --- | --- |
| 1 | Dokumen v0.4, prasyarat, S0 dan S0-rev, S1 |
| 2 | S2, D2 |
| 3 | S3, D1 |
| 4 | S4, S5, D3 |
| 5 | S6, S7 |
| 6 | S6b, S8, uji di HP, bahan presentasi untuk tim presentasi |
| 7 | Cadangan, latihan demo, S6c bila masih ada waktu |

Pengerjaan sendirian, jadi jadwal ini padat. Bila terlambat, urutan yang dikorbankan lebih dulu: S6c (rute OSRM), lalu S6b (peta), lalu bagian aksesibilitas di S8, lalu filter radius di S5, lalu pengurangan data (misalnya 3 apotek per wilayah, 10 obat). Inti yang tidak boleh dikorbankan: S0 sampai S6, dan F11 (simulasi jam) karena skenario demo memakai jam 01.00.

## 7. Catatan harian

Tulis di sini: tanggal, slice, hambatan, keputusan.
