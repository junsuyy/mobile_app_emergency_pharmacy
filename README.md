# Medira

Aplikasi mobile Flutter untuk mencari apotek terdekat di seluruh Bali beserta perkiraan ketersediaan stok obat, dirancang dengan prinsip Pemrograman Berorientasi Objek (PBO).

> **Catatan:** Data apotek bersumber dari snapshot OpenStreetMap Bali (dengan nama dan nomor telepon fiktif/simulasi), sedangkan data stok adalah simulasi. Aplikasi ini bukan pengganti saran medis. (Nama kerja awal proyek di dokumen perancangan: `"ApotekDarurat"`.)

## Fitur Utama

- **Navigasi 3 Tab (`MainShellScreen`):**
  - **Cari:** pencarian obat berdasarkan nama merek atau zat aktif (toleran salah ketik via `FuzzyMatcher`), pintasan ke apotek buka terdekat, dan 8 kategori `Sering dicari`.
  - **Apotek:** direktori apotek sekitar dengan filter `Buka sekarang`, `24 jam`, dan pilihan radius (`5`, `10`, `20`, `50` km).
  - **Darurat:** akses cepat panggilan `112` (membuka dialer tanpa menelepon otomatis), apotek 24 jam terdekat, serta pengaturan tema terang/gelap.
- **Lokasi GPS & Pilih Area Manual (`LocationController`):**
  - Mendeteksi posisi GPS presisi tinggi (`LocationAccuracy.high`) dan menampilkan nama wilayah otomatis (OSM Nominatim via `dart:io` dengan cadangan offline 14 area Bali di `Area.baliAreas`).
  - Mendukung pemilihan manual 14 wilayah Bali lewat `AreaSheet` serta opsi kembali ke `Gunakan lokasi GPS saat ini`.
- **Hasil Pencarian & Obat Pengganti (`ResultsScreen` & `SubstituteService`):**
  - Menampilkan apotek berstok yang diurutkan dari jarak terdekat, status stok (`Tersedia`, `Stok terbatas`), penanda `Perlu resep`, dan peringatan `Data lama, hubungi apotek` jika pembaruan stok lewat dari 24 jam.
  - Menawarkan perluasan radius bertahap (`10`, `20`, `50` km) dan obat pengganti dengan zat aktif sama khusus obat bebas (`OverTheCounterMedicine`).
- **Detail Apotek & Peta Rute OSRM (`DetailScreen` & `PharmacyMap`):**
  - Menampilkan peta OpenStreetMap dengan rute jalan OSRM (`OsrmRouteProvider`, batas waktu 5 detik) beserta cadangan garis lurus Haversine jika offline/gagal.
  - Tombol `Telepon` (membuka dialer `tel:`) dan `Navigasi` (membuka rute di Google Maps).
- **Tema Terang & Gelap + Mode Demo Jam:**
  - Mengikuti tema sistem atau diubah manual, memakai palet Pine/Sage Green, font `PlusJakartaSans`, dan aksesibilitas ukuran font hingga 200%.
  - Tekan lama logo `Medira` di tab `Cari` untuk membuka pengatur jam simulasi demo (mis. `01.00` malam).

## Arsitektur & Penerapan PBO

Ketergantungan lapisan mengalir satu arah: `ui -> controllers -> services -> data -> domain`. Lapisan `domain`, `data`, dan `services` tidak mengimpor widget Flutter (kecuali `rootBundle` pada `JsonAssetDataSource`).

- **Encapsulation:** field `final` dengan validasi pada constructor di model domain (`Coordinate`, `Pharmacy`, `OpeningHours`, `StockEntry`, `Area`, `MedicineGroup`), token desain (`AppColors`, `AppTheme`), `RoutePath`, dan controller state (`LocationController`, `ResultsController`).
- **Abstraction:** kontrak abstrak `PharmacyDataSource`, `LocationProvider`, `RouteProvider`, `ActionLauncher`, `AppClock`, `RankingStrategy`, `TextMatcher`, serta sealed class `ResultsState` dan `LocationResult`.
- **Inheritance:** `OverTheCounterMedicine` & `PrescriptionMedicine` mewarisi `Medicine`; `GenericTarget` & `BrandTarget` mewarisi `SearchTarget`; subkelas `ResultsState` & `LocationResult`; serta widget/layar `StatelessWidget` & `StatefulWidget`.
- **Polymorphism:** perilaku substitusi pada `Medicine.canHaveSubstitute`, strategi peringkat `RankingStrategy.compare`, resolusi rute `StraightLineRouteProvider` vs `OsrmRouteProvider`, `SystemClock` vs `SimulatedClock`, dan `FuzzyMatcher`.

## Struktur Proyek

```text
assets/
├── data/                # Dataset JSON lokal (36 apotek, 15 obat, 205 entri stok)
└── font/                # Font lokal (PlusJakartaSans & AtkinsonHyperlegible)
lib/
├── core/                # Token warna (AppColors), tema (AppTheme), aturan (AppRules), utilitas teks
├── domain/              # Entitas murni & aturan domain (Coordinate, Pharmacy, Medicine, dll.)
├── data/                # Kontrak data (PharmacyDataSource), JsonAssetDataSource, PharmacyRepository
├── services/            # Pencarian, peringkat, substitusi, GPS & label area, OSRM route, dial/maps launcher
├── controllers/         # State management UI berbasis ChangeNotifier & ResultsState
├── ui/
│   ├── screens/         # MainShellScreen, HomeScreen, PharmaciesScreen, EmergencyScreen, ResultsScreen, DetailScreen
│   └── widgets/         # Komponen UI (SearchField, QuickChip, PharmacyMap, AreaSheet, dll.)
├── app.dart             # AppScope & konfigurasi MaterialApp terang/gelap
└── main.dart            # Perakitan dependensi & peluncuran aplikasi
test/
├── domain/              # Unit test model domain & batas wilayah Bali
├── data/                # Unit test data source, validasi dataset D1-D3, & aturan layer
├── services/            # Unit test pencarian, peringkat, lokasi, rute OSRM, substitusi, & launcher
└── widget_test.dart     # Widget test alur UI, navigasi 3 tab, tema, peta, & skenario demo
```

## Dependensi

- `geolocator` (`^14.2.0`): pembacaan koordinat GPS perangkat.
- `url_launcher` (`^6.3.3`): membuka aplikasi telepon (`tel:`) dan Google Maps.
- `flutter_map` (`^8.4.0`) & `latlong2` (`^0.10.1`): tampilan peta OpenStreetMap dan polyline rute (hanya diimpor di lapisan `lib/ui`).

## Cara Menjalankan & Pengujian

Pastikan Flutter SDK terpasang dan perangkat/emulator Android siap:

```bash
# Unduh dependensi
flutter pub get

# Analisis statis & jalankan seluruh unit + widget test
flutter analyze && flutter test

# Jalankan aplikasi di perangkat Android terhubung
flutter run
```

## Referensi Dokumen Proyek

- [PRD.md](PRD.md) — Spesifikasi kebutuhan produk dan skenario demo (A, B, C).
- [DESIGN.md](DESIGN.md) — Arah desain, token warna, tipografi, dan larangan visual.
- [ARCHITECTURE.md](ARCHITECTURE.md) — Pembagian lapisan kode dan pola PBO.
- [PLAN.md](PLAN.md) — Rencana pengerjaan bertahap per slice (`S0`–`S8`, `D1`–`D3`, `S6c`).
