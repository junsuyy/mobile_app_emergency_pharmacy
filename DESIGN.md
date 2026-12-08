# DESIGN: ApotekDarurat (nama kerja)

Versi 0.5 | 8 Desember 2026 | Status: draf untuk validasi (mengikuti PRD v0.4: seluruh Bali, peta di Detail, delapan chip)

Dokumen ini mengatur tampilan dan perilaku layar. Perilaku produk ada di `PRD.md`. Susunan kode ada di `ARCHITECTURE.md`.

## 1. Arah desain

**Pengguna:** orang panik, tengah malam, satu tangan, mata lelah. **Tugas utama:** menemukan satu apotek yang buka dan berstok, lalu menelepon atau menavigasi ke sana.

Tiga prinsip, urut prioritas:

1. **Satu jawaban dulu.** Layar Hasil memberi apotek terbaik di posisi teratas, lengkap dengan tombol aksi. Sisanya pelengkap.
2. **Terbaca dalam kondisi buruk.** Teks besar, kontras tinggi, tombol besar, status tidak bergantung pada warna saja.
3. **Jujur soal ketidakpastian.** Stok adalah perkiraan. Waktu pembaruan dan disclaimer selalu terlihat.

**Satu elemen yang diingat:** kartu apotek teratas dengan jarak besar dan dua tombol aksi di dalamnya. Elemen lain dibuat tenang.

## 2. Referensi: yang diambil dan yang dibuang

Dua referensi yang lu kirim adalah aplikasi belanja apotek (diskon, keranjang, rating, ulasan, foto produk). Aplikasi kita pencari darurat. Maka hanya sebagian yang berguna.

| Dari referensi | Keputusan | Alasan |
| --- | --- | --- |
| Penanda "24/7" pada kartu apotek | **Ambil** | Jam buka adalah informasi inti di malam hari |
| Baris angka ringkas (jarak, jumlah katalog) | **Ubah** | Dipakai untuk jarak, jam tutup, dan status stok |
| Kotak cari di bagian atas, ikon kaca pembesar | **Ambil** | Pola yang sudah dikenal pengguna |
| Bagian "Alternatives" di halaman produk | **Ubah** | Jadi daftar obat pengganti (F8) |
| Hijau sebagai warna apotek | **Ambil** | Salib hijau adalah penanda apotek yang dikenali di Indonesia |
| Banner diskon, keranjang, "Add to cart", harga | **Buang** | Tidak ada jual beli |
| Rating, ulasan, bintang | **Buang** | Data palsu akan mengesankan kualitas yang tidak kita ukur |
| Foto apotek dan foto kemasan obat | **Buang** | Tidak ada foto asli, dan foto stok menambah beban muat |
| Kategori ikon (Dental, Skin care, dan lain-lain) | **Buang** | Orang panik tidak menjelajah |
| Unggah resep | **Buang** | Di luar ruang lingkup |
| Bilah navigasi bawah (Home, Shop, Cart, Account) | **Buang** | Hanya tiga layar, alurnya linear |
| Tab Katalog, Ulasan, FAQ | **Buang** | Satu layar Detail cukup |
| Peta dan garis arah (permintaan pemilik proyek) | **Ambil, terbatas** | Hanya di Detail, garis lurus, tanpa belok demi belok. Rute jalan lewat tombol Navigasi |

## 3. Token desain

### Warna

| Nama | Terang | Gelap | Dipakai untuk |
| --- | --- | --- | --- |
| latar | `#F4F7F5` | `#0E1511` | Latar layar |
| permukaan | `#FFFFFF` | `#17211B` | Kartu teratas, panel |
| permukaan-2 | `#E9EFEB` | `#202C25` | Kolom cari, chip |
| garis | `#CAD6CE` | `#33433A` | Pemisah baris |
| teks | `#15221B` | `#DDE8E0` | Teks utama |
| teks-2 | `#4B5C52` | `#9FB2A6` | Keterangan |
| hijau | `#0E7A4B` | `#4FD18B` | Tombol utama, status Tersedia |
| di-atas-hijau | `#FFFFFF` | `#07210F` | Teks pada tombol hijau |
| tersedia (latar, teks) | `#D9F0E3`, `#0A5A37` | `#163826`, `#8FE3B5` | Lencana Tersedia |
| terbatas (latar, teks) | `#FDF1D8`, `#8A4B00` | `#3A2B0C`, `#F2C36B` | Lencana Stok terbatas |
| tutup (latar, teks) | `#E3E8E5`, `#4B5C52` | `#202C25`, `#9FB2A6` | Lencana Tutup, data lama |
| darurat | `#B3261E` | `#FF8A80` | Tautan 112, pesan galat |
| rute | `#E0342B` | `#FF6B5E` | Garis arah di peta. Hanya di peta |

Aturan warna:
- Mode gelap memakai teks `#DDE8E0`, bukan putih murni, supaya tidak menyilaukan di malam hari.
- Warna tidak membawa makna sendirian. Tiap status punya ikon dan kata.
- Tidak ada gradien dan tidak ada bayangan. Hierarki dibuat dari ukuran, bobot huruf, dan perbedaan warna latar.
- Merah `rute` hanya untuk garis di peta. Merah `darurat` hanya untuk tautan 112 dan galat. Keduanya tidak boleh tertukar.

### Tipografi

Satu keluarga: **Atkinson Hyperlegible** (lisensi OFL, dirancang untuk keterbacaan). Berkas font disimpan di proyek (`assets/fonts`), tidak diunduh saat jalan. Bobot 400 dan 700.

| Peran | Ukuran / tinggi baris | Bobot |
| --- | --- | --- |
| Judul layar | 28 / 34 | 700 |
| Jarak pada kartu teratas | 32 / 36 | 700 |
| Nama apotek | 20 / 26 | 700 |
| Teks isi | 16 / 24 | 400 |
| Tombol | 17 / 20 | 700 |
| Keterangan | 14 / 20 | 400 |

Aturan tipografi:
- Ukuran terkecil 14. Tidak ada teks di bawahnya.
- Teks mengikuti ukuran font sistem HP, sampai 200%. Tata letak tidak boleh pecah.
- Huruf kapital semua tidak dipakai untuk label. Gaya kalimat biasa (sentence case).
- Rata kiri di semua layar.

### Jarak, bentuk, sentuhan

- Skala jarak: 4, 8, 12, 16, 24, 32.
- Area sentuh minimum 48x48. Tombol aksi utama setinggi 56.
- Sudut membulat dibedakan menurut peran, bukan satu nilai untuk semua: tombol 12, kartu teratas 20, chip penuh (pil), baris daftar 0 (dipisah garis tipis).
- Ikon: set Material bawaan Flutter (varian outlined), 24 dengan latar sentuh 48.

## 4. Layar

### Splash

Splash bawaan Android, bukan layar Flutter tambahan. Salib hijau sederhana di tengah, latar token `latar` (terang dan gelap). Tanpa animasi, slogan, atau jeda buatan. Setelah siap, langsung ke Beranda.

### Beranda

```
┌────────────────────────────┐
│ ApotekDarurat       Sanur ▾│  nama kecil, chip lokasi
│                            │
│ Cari obat apa?             │  judul 28
│ ┌────────────────────────┐ │
│ │ 🔍 Nama obat atau merek│ │  kolom cari, fokus otomatis
│ └────────────────────────┘ │
│                            │
│ Sering dicari              │
│ (Paracetamol) (Antasida)   │  chip, satu ketukan langsung ke Hasil
│ (Oralit) (Obat batuk)      │
│ (Obat flu) (Obat maag)     │
│ (Obat diare) (Ibuprofen)   │
│                            │
│ ...                        │
│ Darurat medis? Telepon 112 │  tautan teks, warna darurat
│ Mode demo: stok simulasi   │  keterangan kecil
└────────────────────────────┘
```

Perilaku:
- Mengetik memunculkan saran di bawah kolom, diurutkan dari yang paling cocok. Memilih satu saran membuka layar Hasil.
- Chip "Sering dicari" melewati pengetikan sama sekali. Ada delapan chip, dibungkus ke baris berikutnya.
- Chip lokasi menunjukkan posisi saat ini atau area manual. Mengetuknya membuka panel pilih area.

### Hasil

```
┌────────────────────────────┐
│ ←  Paracetamol 500 mg      │
│ Dekat Sanur · 5 km         │
│ (Buka sekarang ✓) (5 km ▾) │  filter, aktif di awal
│                            │
│ ┌────────────────────────┐ │
│ │ Terdekat dan buka      │ │
│ │ Apotek Sehat 1         │ │
│ │ 0,8 km                 │ │  jarak 32
│ │ ✓ Tersedia             │ │
│ │ Buka 24 jam            │ │
│ │ Stok dicek 12 menit lalu│ │
│ │ [ Telepon ] [ Navigasi ]│ │  dua tombol di dalam kartu
│ └────────────────────────┘ │
│                            │
│ Apotek Sehat 4       1,9 km│  baris biasa, tanpa kartu
│ ! Stok terbatas · s.d. 02.00│
│ ──────────────────────────│
│ Apotek Sehat 7       3,2 km│
│ ✓ Tersedia · 24 jam        │
│                            │
│ Stok adalah perkiraan.     │
│ Telepon apotek untuk       │
│ memastikan.                │
└────────────────────────────┘
```

Perilaku:
- Label kartu teratas "Terdekat dan buka" bila apotek itu buka. Bila filter dimatikan dan apotek itu tutup, labelnya "Terdekat" dengan lencana "Tutup".
- Waktu pembaruan stok tampil di kartu teratas dan Detail. Baris biasa hanya menampilkan peringatan bila datanya lama.
- Hanya satu kartu besar, di posisi teratas. Sisanya baris dengan garis pemisah tipis, bukan kartu sejenis.
- Tombol Telepon dan Navigasi ada di kartu teratas, jadi aksi cukup satu ketukan dari Hasil. Mengetuk badan kartu atau baris membuka layar Detail.
- Navigasi adalah tombol utama (hijau penuh). Telepon adalah tombol sekunder (garis hijau).
- Disclaimer tetap terlihat di bagian bawah daftar.

### Detail

```
┌────────────────────────────┐
│ ←  Apotek Sehat 1          │
│                            │
│ ✓ Tersedia                 │  lencana status, besar
│ Paracetamol 500 mg         │
│ Stok dicek 12 menit lalu   │
│                            │
│ 0,8 km dari posisi Anda    │
│ Buka 24 jam                │
│ Jl. ... No. ..., Sanur     │  alamat
│ ┌────────────────────────┐ │
│ │ peta: pin apotek, titik│ │  tinggi sekitar sepertiga
│ │ Anda, garis merah      │ │  layar
│ │ putus-putus            │ │
│ └────────────────────────┘ │
│ Garis lurus, 0,8 km. Rute  │
│ jalan: ketuk Navigasi.     │
│                            │
│ Stok adalah perkiraan.     │
│ Telepon apotek untuk       │
│ memastikan.                │
│                            │
│ [ Telepon ]  [ Navigasi ]  │  menempel di bawah layar
└────────────────────────────┘
```

Perilaku: tombol aksi menempel di bagian bawah, di zona jangkauan ibu jari. Peta ada di bawah info teks, memakai ubin OpenStreetMap, dengan pin apotek, titik posisi Anda, dan garis merah putus-putus (token `rute`). Putus-putus menandakan arah, bukan jalan. Isi layar bisa digulir, tombol tetap menempel. Tidak ada foto atau tab.

Penanda peta:
- Titik posisi bertepi putih dengan label "Anda". Bila lokasi dipilih manual, labelnya nama area (misalnya "Sanur").
- Pin apotek berlabel nama apotek.
- Zoom awal memuat kedua titik, dengan jarak dari tepi peta.
- Atribusi "© OpenStreetMap contributors" selalu terlihat.
- Bila lokasi manual, teks jarak memakai nama area ("0,8 km dari Sanur"), bukan "dari posisi Anda".

### Panel dan kondisi khusus

| Kondisi | Tampilan | Teks |
| --- | --- | --- |
| Izin lokasi (pertama buka) | Dialog penjelasan sebelum dialog sistem | "Izinkan lokasi supaya kami bisa mencari apotek terdekat dari posisi Anda." Tombol: "Izinkan", "Pilih area sendiri" |
| Lokasi ditolak atau mati | Daftar area di panel bawah, bisa digulir (14 area) | "Lokasi tidak aktif. Pilih area untuk melihat apotek di sekitarnya." |
| Posisi di luar Bali | Pesan dan satu tombol | "Layanan ini baru mencakup Bali. Pilih area untuk melanjutkan." Tombol: "Pilih area" |
| Memuat | Kerangka baris abu-abu, maksimal 1 detik pada data lokal | (tanpa teks) |
| Hasil kosong | Pesan dan dua tombol | "Tidak ada apotek buka yang punya Paracetamol dalam 5 km." Tombol: "Cari sampai 10 km", "Lihat obat pengganti". Perluasan berlanjut ke 20 km, lalu 50 km |
| Tidak ada pengganti | Pesan | "Tidak ada obat pengganti di sekitar. Telepon apotek 24 jam atau hubungi 112 bila gawat." |
| Obat tidak ditemukan | Pesan di bawah kolom cari | "Obat tidak ada di daftar. Coba nama merek atau zat aktifnya." |
| Navigasi gagal dibuka | Spanduk tipis. Aplikasi tidak mendeteksi koneksi internet | "Navigasi tidak bisa dibuka. Periksa internet atau aplikasi peta Anda." |
| Peta tanpa internet | Kotak peta diganti pesan, alamat tetap tampil | "Peta butuh internet. Alamat ada di atas." |
| Obat resep | Lencana + peringatan di Hasil dan Detail | "Perlu resep" dan "Obat ini perlu resep dokter. Hubungi apotek sebelum datang." |
| Data lama (lebih dari 24 jam) | Lencana tutup-gaya | "Data lama, hubungi apotek" |
| Obat pengganti | Judul bagian dan baris obat | "Obat pengganti dengan zat aktif sama" |

## 5. Komponen

`SearchField`, `SuggestionRow`, `QuickChip`, `FilterChip`, `LocationChip`, `StatusBadge` (ikon + kata + warna), `PharmacyHeroCard`, `PharmacyRow`, `ActionButton` (utama dan sekunder), `InfoBanner` (disclaimer, offline, data lama), `EmptyState`, `AreaSheet`, `RadiusSheet`, `PharmacyMap` (peta di Detail).

Satu komponen punya satu tugas. Kartu teratas dan baris biasa adalah dua komponen berbeda, tidak berbagi satu gaya kartu.

## 6. Gerak

- Tidak ada animasi yang berjalan sendiri. Tidak ada masuk bertahap, tidak ada efek saat disentuh pada tiap kartu.
- Gerak hanya sebagai respons aksi: saran muncul saat mengetik, panel bawah naik, tombol menunjukkan tekanan.
- Menghormati pengaturan "kurangi gerak" di HP.

## 7. Aksesibilitas

- Kontras teks minimal 4,5:1 (nilai di tabel warna sudah dihitung).
- Label pembaca layar (TalkBack) di semua tombol dan lencana. Contoh: "Navigasi ke Apotek Sehat 1, 0,8 kilometer".
- Fokus keyboard terlihat.
- Status tidak bergantung pada warna saja.
- Peta punya label pembaca layar yang menyebut jarak. Semua informasi di peta juga ada sebagai teks (alamat, jarak).

## 8. Larangan visual (untuk agen)

- Jangan memakai tema bawaan Flutter. Tentukan `ThemeData` dari token di atas.
- Tidak ada gradien, bayangan tebal, atau latar bermotif.
- Tidak ada emoji sebagai ikon, tidak ada foto stok, tidak ada rating atau ulasan palsu.
- Tidak ada label huruf kapital semua, tidak ada penomoran dekoratif, tidak ada tanda panah di akhir teks tombol.
- Tidak ada kartu seragam bersusun untuk semua konten.
- Tidak ada teks sambutan seperti "Selamat datang" atau slogan di layar.
- Tidak ada bilah navigasi bawah dan tidak ada menu hamburger.
- Salib hijau dibuat sebagai bentuk sederhana, bukan emoji atau gambar unduhan.
- Pin peta dibuat dari bentuk sederhana, bukan emoji atau gambar unduhan. Peta tidak menggantikan informasi teks.

## 9. Perubahan PRD yang diterima (v0.3 dan v0.4)

1. **Chip "Sering dicari" di Beranda** (tambahan F1): melewati pengetikan.
2. **Tombol Telepon dan Navigasi di kartu teratas Hasil** (ubahan F3 dan F5): aksi satu ketukan dari Hasil.
3. **Tautan 112 di Beranda:** dipindah dari "bila ada waktu" ke wajib, karena hanya satu baris teks.
4. **Keterangan "Mode demo: stok simulasi"** di Beranda: jujur ke pengguna dan dosen.
5. **Aplikasi bekerja tanpa internet** untuk daftar apotek (data lokal). Hanya Navigasi dan ubin peta yang butuh internet.
6. **Cakupan seluruh Bali** (v0.4): 14 area manual, kondisi "di luar Bali", perluasan radius sampai 50 km.
7. **Peta di Detail** (v0.4): pin, posisi Anda, garis merah putus-putus. Token warna `rute`.
8. **Delapan chip "Sering dicari"** (v0.4), naik dari empat.

## 10. Pertanyaan terbuka

- Kata ganti sudah diputuskan: "Anda".
- Nama final dan logo aplikasi.
- Daftar chip "Sering dicari": delapan obat bebas, ditetapkan di paket D2.
