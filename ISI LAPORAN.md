# Panduan Isi Laporan & Konteks Proyek — Medira

Dokumen ini berisi **bagian-bagian penting yang wajib tercantum di laporan tugas kuliah PBO** beserta **konteks fakta proyek yang terverifikasi** agar saat diberikan ke AI lain untuk membantu menyusun laporan, AI tersebut tidak berhalusinasi menambah fitur, teknologi, atau klaim yang tidak ada.

---

## Catatan Anti-Halusinasi (Wajib Dibaca AI Penyusun Laporan)

Gunakan **hanya** fakta pada dokumen ini. **Dilarang mengarang atau mengklaim adanya:**
- Login, akun pengguna, atau autentikasi.
- Backend server, database cloud (Firebase, Supabase, MySQL, PostgreSQL, SQLite lokal), atau panel admin apotek.
- Fitur belanja obat: keranjang, harga obat, promo/diskon, checkout, pembayaran, kurir antar, atau unggah resep.
- Konsultasi dokter, chat apoteker, rating/ulasan toko, atau foto kemasan/gedung apotek.
- Stok obat realtime nyata dari sistem kasir apotek (stok saat ini adalah **data simulasi JSON lokal**).
- Navigasi suara/belok-demi-belok di dalam aplikasi (navigasi rute berkendara dialihkan ke aplikasi eksternal Google Maps).
- Package state management pihak ketiga seperti Provider, Bloc, Riverpod, atau GetX (state memakai `ChangeNotifier` dan `InheritedWidget` bawaan Flutter).

---

## Bagian Penting yang Harus Tercantum di Laporan

### 1. Identitas Aplikasi & Latar Belakang Masalah
- **Nama Aplikasi:** Medira *(sebelumnya memakai nama kerja `ApotekDarurat` di dokumen perancangan)*.
- **Platform:** Android (dibangun dengan Flutter & Dart).
- **Latar Belakang Masalah:** Masyarakat yang membutuhkan obat mendesak—terutama di malam hari atau tengah malam—sering kali harus mendatangi atau menelepon apotek satu per satu karena tidak tahu apotek mana yang masih buka dan memiliki stok obat yang dicari. Kondisi darurat menuntut aplikasi yang cepat dibaca satu tangan, tidak penuh iklan/keranjang belanja, dan langsung mengarahkan pengguna ke apotek yang paling tepat.
- **Tujuan Sistem:** Membantu pengguna menemukan apotek buka terdekat yang memiliki perkiraan stok obat yang dicari (atau obat pengganti yang aman jika stok habis), lalu langsung menghubungi atau menavigasi ke apotek tersebut dalam beberapa ketukan saja.

### 2. Ruang Lingkup & Batasan Sistem
- **Cakupan Wilayah:** Seluruh Provinsi Bali (9 kabupaten/kota: Denpasar, Badung, Gianyar, Tabanan, Klungkung, Bangli, Karangasem, Buleleng, Jembrana), dengan titik fokus demonstrasi di Sanur.
- **Data Simulasi & Kejujuran Sistem:**
  - Koordinat lokasi berasal dari snapshot OpenStreetMap Bali, tetapi **nama apotek** (`Apotek Sehat 1` s.d. `36`) dan **nomor telepon** (`+62361000101` s.d. `+62365000136`) sengaja dibuat fiktif/simulasi agar tidak mengklaim stok atau mengganggu operasional apotek sungguhan.
  - Data stok bersifat perkiraan simulasi, dilengkapi label waktu pembaruan (`Data lama, hubungi apotek` jika lebih dari 24 jam) dan anjuran untuk menelepon apotek sebelum berangkat.
  - Aplikasi **bukan pengganti nasihat medis**.

### 3. Fitur Utama & Alur Pengguna
Cantumkan pembagian antarmuka yang ringkas sesuai kondisi aktual aplikasi:

- **Struktur 3 Tab Utama (`MainShellScreen`):**
  1. **Tab `Cari` (`HomeScreen`):**
     - Kolom pencarian obat berdasarkan nama merek maupun zat aktif (toleran kesalahan ketik lewat pencocokan fuzzy).
     - Kartu pintasan cepat untuk langsung melihat apotek yang sedang buka saat ini.
     - Grid 8 kategori populer `Sering dicari` (satu ketuk langsung menampilkan hasil, misalnya Paracetamol, Antasida, Oralit, Ibuprofen, dll.).
     - Akses cepat darurat `112` serta informasi mode demo simulasi.
     - Fitur tersembunyi demo: **tekan lama logo `Medira`** untuk mengubah jam simulasi (contoh pukul `01.00` malam) saat presentasi/pengujian kondisi malam hari.
  2. **Tab `Apotek` (`PharmaciesScreen`):**
     - Direktori apotek sekitar yang diurutkan dari terdekat tanpa perlu mengetik obat terlebih dahulu.
     - Dilengkapi filter `Buka sekarang`, `24 jam`, serta pilihan radius jarak.
  3. **Tab `Darurat` (`EmergencyScreen`):**
     - Kartu panggilan gawat darurat `112` (membuka layar dialer HP tanpa menelepon otomatis agar aman).
     - Informasi apotek 24 jam terdekat beserta tombol `Telepon` dan `Navigasi`.
     - Pengaturan pergantian tema terang dan gelap secara manual.

- **Alur Pencarian Hasil & Detail:**
  - **Layar `Hasil` (`ResultsScreen`):**
    - Menampilkan hanya apotek berstok (stok `0` disaring keluar).
    - Apotek terdekat disorot di kartu utama teratas lengkap dengan jarak, status stok (`Tersedia` / `Stok terbatas`), jam tutup, usia pembaruan data, serta tombol langsung `Telepon` dan `Navigasi`.
    - Filter default `Buka sekarang` aktif di awal (bisa dimatikan untuk melihat apotek yang sudah tutup) dan pengaturan radius bertahap (`5 km` -> `10 km` -> `20 km` -> `50 km`).
    - Penanganan obat resep (lencana `Perlu resep` dan peringatan konfirmasi ke apotek), data stok kedaluwarsa (`> 24` jam), lokasi di luar cakupan Bali, serta saran **obat pengganti** berzat aktif/kekuatan/bentuk sama (khusus obat bebas; obat resep diblokir dari saran pengganti).
  - **Layar `Detail` (`DetailScreen`):**
    - Menampilkan informasi lengkap apotek, status stok atau status buka (saat dibuka dari tab direktori `Apotek`), alamat, telepon, peta lokasi, daftar obat pengganti yang tersedia, serta tombol `Telepon` dan `Navigasi` yang tetap menempel di bagian bawah layar.

### 4. Lokasi, Pemetaan, & Navigasi (Bagian Teknis Tingkat Tinggi)
- **Deteksi Lokasi Akurat:**
  - Menggunakan GPS presisi tinggi perangkat (`geolocator`) secara in-memory (koordinat pengguna **tidak disimpan** ke penyimpanan permanen).
  - Nama wilayah/kecamatan pada chip lokasi terisi otomatis menggunakan reverse-geocoding OSM Nominatim dengan cadangan offline ke 14 daftar area Bali (`Area.baliAreas`) bila tidak ada internet.
  - Pengguna tetap dapat berpindah ke area manual (14 wilayah Bali) atau kembali memilih `"Gunakan lokasi GPS saat ini"` kapan saja lewat panel pilih area.
- **Peta & Rute Jalan:**
  - Menggunakan peta interaktif OpenStreetMap (`flutter_map`) khusus di layar `Detail`.
  - Jarak di daftar hasil dihitung cepat secara offline menggunakan rumus **Haversine** (garis lurus).
  - Pada layar `Detail`, rute jalan dihitung satu kali lewat layanan publik **OSRM** (batas waktu 5 detik) untuk menampilkan jalur mengikuti jalan dan dua keterangan jarak (garis lurus serta jarak rute jalan), dengan cadangan otomatis kembali ke garis lurus bila perangkat sedang offline/lambat.
  - Tombol `Navigasi` membuka Google Maps langsung ke koordinat tujuan (`url_launcher`), dan `Telepon` membuka dialer HP (`tel:`).

### 5. Arsitektur Aplikasi & Penerapan Pemrograman Berorientasi Objek (PBO)
Ini bagian inti penilaian mata kuliah PBO—jelaskan alurnya secara konseptual dan tunjukkan contoh kelasnya:

- **Arsitektur Berlapis (Layered Architecture) Satu Arah:**
  `ui -> controllers -> services -> data -> domain`
  Lapisan logika dan data (`domain`, `data`, `services`) terpisah bersih dari tampilan (`ui`) sehingga seluruh aturan bisnis dapat diuji tanpa antarmuka layar.
- **Penerapan 4 Pilar PBO:**
  1. **Encapsulation (Enkapsulasi):**
     - Model data memakai properti `final` (immutable) dan memvalidasi nilai di constructor agar objek tidak pernah berada dalam keadaan tidak valid—misalnya menolak koordinat luar jangkauan pada `Coordinate`, stok negatif pada `StockEntry`, jam invalid pada `OpeningHours`, serta memusatkan konstanta aturan bisnis pada `AppRules`.
  2. **Abstraction (Abstraksi):**
     - Ketergantungan eksternal (sumber data, jam sistem, penyedia lokasi GPS, penyedia rute peta, pencocok teks, dan peluncur aksi) disembunyikan di balik class abstrak (`PharmacyDataSource`, `AppClock`, `LocationProvider`, `RouteProvider`, `TextMatcher`, `ActionLauncher`) dan state layar (`ResultsState`, `LocationResult`).
  3. **Inheritance (Pewarisan):**
     - Pemodelan jenis obat menurunkan `OverTheCounterMedicine` (obat bebas) dan `PrescriptionMedicine` (obat resep) dari induk abstrak `Medicine`.
     - Target pencarian menurunkan `GenericTarget` (berdasarkan zat aktif) dan `BrandTarget` (berdasarkan merek) dari `SearchTarget`.
     - Seluruh komponen layar dan widget mewarisi `StatelessWidget` / `StatefulWidget`, serta controller mewarisi `ChangeNotifier`.
  4. **Polymorphism (Polimorfisme):**
     - Perilaku berbeda lewat kontrak yang sama: `OverTheCounterMedicine` mengizinkan substitusi (`canHaveSubstitute = true`), sedangkan `PrescriptionMedicine` melarang substitusi dan menyediakan teks peringatan resep (`warningText`).
     - `OsrmRouteProvider` dan `StraightLineRouteProvider` dapat saling ditukar di balik kontrak `RouteProvider` tanpa mengubah layar `Detail`.
     - `SimulatedClock` menggantikan `SystemClock` untuk keperluan demo malam hari melalui kontrak `AppClock`, dan `FuzzyMatcher` menggantikan pencocokan teks biasa melalui `TextMatcher`.

### 6. Desain Antarmuka (UI/UX) & Aksesibilitas
- **Fokus Kondisi Darurat:** Hirarki visual menekankan satu jawaban terbaik di posisi atas (jarak besar dengan angka tabular, badge status yang menggabungkan warna + ikon + teks agar ramah buta warna).
- **Identitas Visual:** Palet warna **Pine Green** (mode terang) dan **Muted Sage Green** (mode gelap) mengikuti pengaturan sistem atau tombol manual, menggunakan tipografi lokal **Plus Jakarta Sans** (`Regular` & `Bold`), serta skala sudut membulat berbasis peran (`0` untuk baris daftar, `8` untuk tombol/input/chip kategori, `14` untuk kartu utama/peta/sheet, dan bentuk pil untuk filter/status).
- **Aksesibilitas:** Mendukung pembesaran huruf sistem hingga **200%** tanpa teks terpotong/overflow dan ukuran target sentuh minimum `48x48` dp.

### 7. Pengujian & Hasil Verifikasi
Sertakan ringkasan pengujian yang benar-benar dilakukan dan terbukti lulus:
- **Tiga Skenario Demo Utama (diuji pada jam simulasi malam `01.00` di Sanur):**
  - **Skenario A (Obat Umum — Paracetamol):** Menampilkan apotek 24 jam terdekat yang buka dan berstok (`Tersedia`).
  - **Skenario B (Merek Kosong — Panadol):** Melewati apotek terdekat yang stoknya `0` dan otomatis menampilkan apotek berikutnya yang buka tengah malam (jam operasional melewati tengah malam `18.00–02.00`) dan berstok.
  - **Skenario C (Kosong di Radius Awal — Biogesic):** Tidak tersedia dalam radius `5 km` saat malam hari, lalu aplikasi menawarkan perluasan radius (`10 km` / `20 km` / `50 km`) dan rekomendasi obat pengganti berzat aktif sama (`Sanmol`).
- **Pengujian Otomatis:**
  - Dataset tervalidasi memuat `36` apotek (4 per wilayah di 9 kabupaten/kota Bali), `15` produk obat, dan `205` entri stok simulasi.
  - Seluruh pemeriksaan kode statis (`flutter analyze`) mencatat `0` isu dan seluruh `48` skenario pengujian otomatis (`flutter test` mencakup layer `domain`, `data`, `services`, dan `widget_test`) dinyatakan **lulus semua (`48/48`)**.

### 8. Keterbatasan & Pengembangan Lanjutan
- **Keterbatasan Saat Ini:**
  - Data stok masih bersifat statis/simulasi di file JSON lokal karena belum tersedia API publik gratis untuk stok apotek di Indonesia.
  - Sebaran 36 apotek dibuat merata (4 per kabupaten/kota) untuk kebutuhan demo cakupan seluruh Bali, bukan mengikuti kepadatan apotek asli.
- **Pengembangan Lanjutan:**
  - Karena akses data sudah diabstraksikan melalui `PharmacyDataSource`, sistem dapat disambungkan ke backend/REST API dan panel admin mitra apotek untuk pembaruan stok secara realtime tanpa merombak logika aplikasi maupun tampilan UI.

---

## Ringkasan Paket & Asset Proyek (Referensi Lampiran)
- **Dependency utama (`pubspec.yaml`):** `geolocator` (`^14.2.0`), `url_launcher` (`^6.3.3`), `flutter_map` (`^8.4.0`), `latlong2` (`^0.10.1`).
- **Dataset lokal:** `assets/data/pharmacies.json`, `assets/data/medicines.json`, `assets/data/stock.json`.
- **Font lokal:** `assets/font/PlusJakartaSans-Regular.ttf` dan `PlusJakartaSans-Bold.ttf` (beserta cadangan `AtkinsonHyperlegibleNext`).
- **Konfigurasi Android:** `AndroidManifest.xml` (izin `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, serta `<queries>` `tel` dan `https`), splash vector bawaan Android, dan adaptive icon launcher.
