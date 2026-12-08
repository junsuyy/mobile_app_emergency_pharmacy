# ARCHITECTURE: ApotekDarurat (nama kerja)

Versi 0.2 | 8 Desember 2026 | Status: draf untuk validasi (mengikuti PRD v0.4)

Dokumen ini mengatur susunan kode dan penerapan PBO. Perilaku produk ada di `PRD.md`, tampilan di `DESIGN.md`. Kode di sini ditulis dalam Dart (Flutter).

## 1. Prinsip

1. **Logika bisnis tidak ada di widget.** Aturan R1 sampai R10 hidup di class biasa yang bisa diuji tanpa layar.
2. **Satu arah ketergantungan.** Lapisan atas boleh memakai lapisan bawah, tidak sebaliknya.
3. **Sumber yang bisa diganti diberi antarmuka.** Data, jam, lokasi, urutan hasil, dan pencocok teks masing-masing berada di balik abstract class.
4. **Sesedikit mungkin package.** Hanya `geolocator`, `url_launcher`, dan (mulai S6b) `flutter_map` dengan `latlong2`. Tidak ada package state management, injeksi dependensi, atau pembuat kode.
5. **Satu tempat untuk angka aturan.** Batas stok, langkah radius (5, 10, 20, 50 km), batas data lama, dan kotak batas Bali ada di class `AppRules`.

## 2. Lapisan dan arah ketergantungan

```
ui  →  controllers  →  services  →  data  →  domain
```

| Lapisan | Tugas | Boleh mengimpor Flutter? |
| --- | --- | --- |
| `domain` | Model dan aturan yang melekat pada data (Medicine, Pharmacy, StockEntry, dan lain-lain) | Tidak |
| `data` | Membaca dan menyediakan data (antarmuka sumber data, repository) | Tidak (kecuali `rootBundle` di satu class) |
| `services` | Logika bisnis: pencarian, urutan, pengganti, jam, lokasi, peluncur aksi | Tidak |
| `controllers` | Menyimpan state layar dan memberi tahu UI bila berubah (`ChangeNotifier`) | Hanya `foundation` |
| `ui` | Layar dan widget | Ya |

Aturan yang harus dijaga agen: `domain`, `data`, dan `services` tidak boleh `import 'package:flutter/material.dart'`. `flutter_map` dan `latlong2` hanya diimpor di `ui`. Layanan memakai `Coordinate` milik sendiri.

## 3. Struktur folder

```
lib/
  main.dart                   // merakit semua objek (composition root)
  app.dart                    // MaterialApp, tema, AppScope
  core/
    app_rules.dart            // AppRules: batas stok, langkah radius, data lama, kotak Bali
    app_theme.dart            // ThemeData terang dan gelap dari token DESIGN.md
    app_colors.dart           // token warna
    text_utils.dart           // normalisasi teks (huruf kecil, hapus tanda baca)
  domain/
    coordinate.dart
    opening_hours.dart
    medicine.dart             // Medicine, OverTheCounterMedicine, PrescriptionMedicine
    medicine_group.dart
    search_target.dart        // SearchTarget, GenericTarget, BrandTarget
    pharmacy.dart
    stock_entry.dart
    stock_status.dart
    search_result.dart
    area.dart
  data/
    pharmacy_data_source.dart       // abstract
    json_asset_data_source.dart
    pharmacy_repository.dart
  services/
    app_clock.dart                  // AppClock, SystemClock, SimulatedClock
    location_provider.dart          // LocationProvider, GpsLocationProvider
    text_matcher.dart               // TextMatcher, ContainsMatcher, FuzzyMatcher
    medicine_search_service.dart
    pharmacy_search_service.dart
    ranking_strategy.dart           // RankingStrategy, NearestFirstStrategy
    substitute_service.dart
    action_launcher.dart
    route_provider.dart             // RouteProvider, StraightLineRouteProvider, OsrmRouteProvider (S6c)
  controllers/
    location_controller.dart
    medicine_search_controller.dart
    results_controller.dart
    results_state.dart              // sealed class dan turunannya
  ui/
    screens/ home_screen.dart, results_screen.dart, detail_screen.dart
    widgets/ (komponen di DESIGN.md bagian 5)
assets/
  data/ pharmacies.json, medicines.json, stock.json
  fonts/ AtkinsonHyperlegible (400, 700)
test/
```

## 4. Kelas dan tugasnya

### domain

| Kelas | Tugas |
| --- | --- |
| `Coordinate` | Lintang dan bujur. Method `distanceKmTo(other)` memakai rumus Haversine (R1). |
| `OpeningHours` | Jam buka, jam tutup, atau penanda 24 jam. `isOpenAt(DateTime)` menangani jam yang melewati tengah malam (R3). `closingLabel()` untuk teks "Buka sampai 02.00". |
| `Medicine` (abstract) | Satu produk: id, merek, zat aktif, kekuatan, bentuk, alias, penanda sering dicari (`isPopular`). Anggota abstrak: `category`, `canHaveSubstitute`, `warningText`. |
| `OverTheCounterMedicine` | Turunan `Medicine`. `canHaveSubstitute` bernilai benar. |
| `PrescriptionMedicine` | Turunan `Medicine`. `canHaveSubstitute` bernilai salah. `warningText` berisi peringatan resep (R6). |
| `MedicineGroup` | Kunci kelompok: zat aktif + kekuatan + bentuk. Dipakai untuk pencarian generik dan pengganti (R5, R7). |
| `SearchTarget` (abstract) | Yang dicari pengguna. Method `matches(Medicine)` dan `label`. |
| `GenericTarget` | Semua merek dalam satu `MedicineGroup`. |
| `BrandTarget` | Satu merek saja. |
| `Pharmacy` | Id, nama, alamat, telepon, `Coordinate`, `OpeningHours`, wilayah (kabupaten atau kota), dan penanda titik buatan (`isSynthetic`). |
| `StockEntry` | Stok satu obat di satu apotek: jumlah dan waktu pembaruan. `status` mengikuti R2. `isStale(now)` mengikuti R8. Jumlah tidak boleh negatif. |
| `StockStatus` | Enum: tersedia, terbatas, habis. Pembuat `fromQuantity(int)`. |
| `SearchResult` | Satu baris hasil: `Pharmacy`, `Medicine` yang tersedia, `StockEntry`, jarak, `isOpen`. |
| `Area` | Nama area dan `Coordinate` untuk pilihan lokasi manual (F2). Daftar tetap 14 area Bali disimpan sebagai konstanta di class ini, bukan di JSON. |

### data

| Kelas | Tugas |
| --- | --- |
| `PharmacyDataSource` (abstract) | Kontrak: `loadPharmacies()`, `loadMedicines()`, `loadStock()`. |
| `JsonAssetDataSource` | Membaca tiga berkas JSON dari `assets/data`. Mengubah JSON menjadi objek domain. |
| `PharmacyRepository` | Memegang satu `PharmacyDataSource`, memuat data sekali, menyimpannya di memori, dan menjawab kueri sederhana (semua obat, stok per obat, apotek per id). |

### services

| Kelas | Tugas |
| --- | --- |
| `AppClock` (abstract) | `now()`. |
| `SystemClock` | Jam HP. |
| `SimulatedClock` | Jam yang diatur manual untuk demo (F11). |
| `LocationProvider` (abstract) | `current()` mengembalikan lokasi atau status gagal (ditolak, mati). |
| `GpsLocationProvider` | Memakai `geolocator`. |
| `TextMatcher` (abstract) | `score(query, target)`. |
| `ContainsMatcher` | Cocok bila teks memuat kata kunci. |
| `FuzzyMatcher` | Toleran salah ketik ringan (jarak edit kecil). |
| `MedicineSearchService` | Mengubah ketikan menjadi daftar saran (`SearchTarget`): satu saran generik per `MedicineGroup` dan satu saran per merek. Memakai `TextMatcher` (R7). |
| `RankingStrategy` (abstract) | `rank(List<SearchResult>)`. |
| `NearestFirstStrategy` | Jarak naik. Jarak sama: nama. Pengurutan tidak boleh mengandalkan `sort` stabil, jadi pembanding menulis aturan seri secara eksplisit (R1). |
| `PharmacySearchService` | Menjalankan pencarian: ambil stok untuk `SearchTarget`, buang stok 0, hitung jarak, terapkan filter buka dan radius, lalu urutkan lewat `RankingStrategy` (R1 sampai R4). |
| `SubstituteService` | Mencari merek lain dalam `MedicineGroup` yang sama. Mengembalikan kosong bila `canHaveSubstitute` salah (R5, R6). |
| `ActionLauncher` | Membuka dialer (Telepon, 112) dan Google Maps (Navigasi) lewat `url_launcher`. |
| `RouteProvider` (abstract) | `route(Coordinate from, Coordinate to)` mengembalikan daftar titik garis. |
| `StraightLineRouteProvider` | Dua titik: asal dan tujuan (S6b). |
| `OsrmRouteProvider` | Opsional (S6c). Rute jalan lewat OSRM memakai `dart:io`. Bila gagal, jatuh ke garis lurus. |

### controllers

| Kelas | Tugas |
| --- | --- |
| `LocationController` | Menyimpan lokasi aktif (GPS atau `Area`). Meminta izin sekali saat pertama buka (F2). |
| `MedicineSearchController` | Menyimpan ketikan dan saran. Dinamai bukan `SearchController` supaya tidak bentrok dengan kelas Flutter. |
| `ResultsController` | Menyimpan `ResultsState`, radius, dan filter buka. Menjalankan `PharmacySearchService`. Bila lokasi aktif di luar kotak Bali (`AppRules`), mengeluarkan `ResultsOutsideCoverage` tanpa mencari. |
| `ResultsState` (sealed) | Turunan: `ResultsLoading`, `ResultsData`, `ResultsEmpty` (dengan opsi perluas radius dan daftar pengganti), `ResultsLocationNeeded`, `ResultsOutsideCoverage`, `ResultsError`. UI memakai `switch` yang wajib menangani semua turunan, jadi tidak ada kondisi khusus yang terlupa (F6). |

Semua controller turunan `ChangeNotifier`. UI membacanya lewat `ListenableBuilder`.

### ui

`HomeScreen`, `ResultsScreen`, `DetailScreen`. Widget sesuai `DESIGN.md` bagian 5. Layar hanya menampilkan state dan meneruskan aksi pengguna ke controller. Tidak ada aturan bisnis di sini.

## 5. Merakit objek

`main.dart` membuat semua objek dalam satu tempat, lalu `AppScope` (satu `InheritedWidget`) menyediakannya ke layar.

```
JsonAssetDataSource → PharmacyRepository
SystemClock
GpsLocationProvider
FuzzyMatcher → MedicineSearchService
NearestFirstStrategy → PharmacySearchService
SubstituteService
ActionLauncher
StraightLineRouteProvider (S6b; OsrmRouteProvider di S6c)
→ LocationController, MedicineSearchController, ResultsController
```

Mengganti sumber data, jam, atau lokasi berarti mengganti satu baris di `main.dart`.

## 6. Penerapan PBO (bahan sidang)

| Konsep | Di mana | Penjelasan singkat |
| --- | --- | --- |
| Encapsulation | `StockEntry`, `OpeningHours`, `PharmacyRepository` | Field `final` atau privat. Validasi di constructor. Cara jam tengah malam dihitung, dan cara data dimuat, tersembunyi di dalam class. |
| Inheritance | `Medicine` → `OverTheCounterMedicine`, `PrescriptionMedicine`. `ResultsState` → enam turunan. `SearchTarget` → `GenericTarget`, `BrandTarget`. | Perilaku umum di induk, perbedaan di turunan. |
| Abstraction | `PharmacyDataSource`, `AppClock`, `LocationProvider`, `RankingStrategy`, `TextMatcher`, `RouteProvider` | Layanan hanya tahu kontraknya, tidak tahu implementasinya. |
| Polymorphism | `medicine.canHaveSubstitute`, `target.matches(m)`, `clock.now()`, `strategy.rank(...)`, `routeProvider.route(...)` | Satu pemanggilan, perilaku berbeda tergantung objeknya. Contoh nyata: `SimulatedClock` menggantikan `SystemClock` tanpa mengubah kode lain. |
| Composition | `Pharmacy` memiliki `Coordinate` dan `OpeningHours`. `PharmacySearchService` memiliki repository dan strategi. | Objek besar dirakit dari objek kecil. |

## 7. Peta aturan PRD ke kode

| Aturan | Dikerjakan oleh |
| --- | --- |
| R1 Urutan | `PharmacySearchService`, `NearestFirstStrategy`, `Coordinate` |
| R2 Status stok | `StockStatus.fromQuantity`, `AppRules` |
| R3 Jam buka | `OpeningHours`, `AppClock` |
| R4 Radius | `PharmacySearchService`, `ResultsController`, `AppRules` |
| R5 Pengganti | `SubstituteService`, `MedicineGroup` |
| R6 Obat resep | `PrescriptionMedicine` |
| R7 Pencarian | `MedicineSearchService`, `TextMatcher`, `SearchTarget` |
| R8 Data lama | `StockEntry.isStale`, `AppRules` |
| R9 Disclaimer | `ui` (teks tetap) |
| R10 Privasi | `LocationProvider` hanya mengembalikan koordinat ke memori, tidak menyimpannya |
| F14, F15 Peta dan rute | `PharmacyMap` (ui), `RouteProvider`, `Coordinate` |

## 8. Data

Tiga berkas JSON di `assets/data`, dibaca oleh `JsonAssetDataSource`.

```json
// pharmacies.json
{ "id": "ph01", "name": "Apotek Sehat 1", "address": "Jl. ...", "phone": "+62361...",
  "lat": -8.68, "lng": 115.26,
  "hours": { "is24h": false, "open": "08:00", "close": "22:00" },
  "region": "Denpasar", "isSynthetic": false }

// medicines.json
{ "id": "md01", "brand": "Sanmol", "activeIngredient": "Paracetamol",
  "strength": "500 mg", "form": "Tablet", "category": "bebas", "aliases": [], "isPopular": true }

// stock.json
{ "pharmacyId": "ph01", "medicineId": "md01", "quantity": 12, "updatedMinutesAgo": 12 }
```

**Catatan penting:** waktu pembaruan stok disimpan sebagai `updatedMinutesAgo` (menit yang lalu), bukan tanggal tetap. Saat dimuat, aplikasi menghitung `updatedAt = sekarang - updatedMinutesAgo`. Kalau memakai tanggal tetap, semua stok menjadi "data lama" sehari setelah berkas dibuat dan demo rusak. Beberapa baris sengaja bernilai lebih dari 1440 menit untuk memperagakan peringatan data lama (R8).

**Wilayah.** Nilai `region` adalah salah satu dari sembilan: Denpasar, Badung, Gianyar, Tabanan, Klungkung, Bangli, Karangasem, Buleleng, Jembrana. Tiap wilayah punya tepat 4 apotek (sebaran diratakan). `isSynthetic: true` menandai titik buatan yang ditambahkan karena OSM kurang dari 4 apotek di wilayah itu. Delapan obat bebas bertanda `isPopular: true` menjadi chip "Sering dicari".

## 9. Package dan konfigurasi

| Package | Dipakai untuk |
| --- | --- |
| `geolocator` | Izin dan posisi GPS |
| `url_launcher` | Telepon, 112, dan Google Maps |
| `flutter_map` | Peta di Detail (mulai S6b) |
| `latlong2` | Tipe koordinat yang diminta `flutter_map` (mulai S6b) |

- Versi dan konfigurasi Android (izin lokasi, deklarasi `queries` untuk membuka tautan) mengikuti dokumentasi kedua package di pub.dev. Agen wajib memeriksanya di sana, jangan menebak dari ingatan.
- Ubin OpenStreetMap butuh izin internet di Android dan identitas aplikasi pada permintaan ubin. Ikuti dokumentasi `flutter_map` dan kebijakan penggunaan ubin OSM. Jangan menebak dari ingatan. Permintaan rute OSRM (S6c) memakai `dart:io`, tanpa package tambahan.
- Font Atkinson Hyperlegible disimpan di `assets/fonts` dan didaftarkan di `pubspec.yaml`.

## 10. Pengujian

Logika murni diuji dengan `flutter test`, tanpa layar. Prioritas:

- `OpeningHours.isOpenAt`: jam normal, 24 jam, melewati tengah malam.
- `StockStatus.fromQuantity`: batas 0, 1, 5, 6.
- `Coordinate.distanceKmTo`: dua titik yang jaraknya diketahui.
- `NearestFirstStrategy`: urutan dan aturan seri.
- `SubstituteService`: obat bebas mendapat pengganti, obat resep tidak.
- `StraightLineRouteProvider`: mengembalikan dua titik, asal lalu tujuan.
- Cakupan Bali: titik di Sanur di dalam kotak, titik di Surabaya di luar.

Uji layar dilakukan manual di HP memakai kriteria selesai di `PRD.md` dan tiga skenario demo.

## 11. Di luar versi ini

Database lokal (SQLite), sumber data live (OpenStreetMap atau server), state management dengan package, router, pembuat kode JSON, banyak bahasa, peta offline, rute belok demi belok di dalam aplikasi. Karena akses data ada di balik `PharmacyDataSource`, semuanya bisa ditambahkan sebagai implementasi baru tanpa mengubah layar.

## 12. Pertanyaan terbuka

- Gerakan untuk membuka pengaturan simulasi jam (usul: tekan lama pada nama aplikasi di Beranda).
- Jumlah dan isi obat serta apotek dummy (dikerjakan di paket data D1 sampai D3 pada `PLAN.md`).
