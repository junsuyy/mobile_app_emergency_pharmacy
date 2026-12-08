# PRD: ApotekDarurat (nama kerja)

Versi 0.5 | 8 Desember 2026 | Status: draf untuk validasi (seluruh Bali, peta di Detail, delapan chip)

Dokumen ini menjelaskan APA yang dilakukan produk. Susunan kode ada di `ARCHITECTURE.md`, tampilan di `DESIGN.md`, urutan kerja di `PLAN.md`.

## 1. Ringkasan

ApotekDarurat adalah aplikasi Android untuk mencari apotek terdekat yang buka dan memiliki stok obat tertentu. Pengguna memilih obat, dan aplikasi menampilkan apotek yang berstok, diurutkan dari yang terdekat. Sasaran utamanya orang yang butuh obat mendesak di malam hari dan tidak mau berkeliling ke apotek yang kosong.

Wilayah: seluruh Bali (sembilan kabupaten dan kota). Titik demo di Sanur. Data stok adalah simulasi.

## 2. Masalah dan pengguna

**Pengguna:** orang yang butuh obat segera, sering tengah malam, dalam kondisi panik. Biasanya memegang HP dengan satu tangan.

**Masalah:** pengguna harus mendatangi atau menelepon apotek satu per satu. Banyak apotek tutup atau tidak punya obatnya, sehingga waktu terbuang di saat yang genting.

**Konsekuensi untuk produk:** layar harus sederhana, tulisan besar, jawaban cepat, dan jujur tentang ketidakpastian stok.

## 3. Tujuan dan ukuran sukses

- **T1.** Obat ketemu dalam 3 ketukan setelah pengguna selesai mengetik.
- **T2.** Tiga skenario demo (bagian 11) berjalan tanpa error di HP Android.
- **T3.** Semua kondisi khusus (kosong, error, izin ditolak) punya tampilan sendiri.
- **T4.** Penerapan PBO terlihat jelas di kode (dijelaskan di `ARCHITECTURE.md`).

## 4. Ruang lingkup

**Masuk:** pencarian obat dengan pintasan obat umum, lokasi pengguna, daftar apotek berstok, detail apotek, peta lokasi di Detail (garis lurus ke apotek), telepon dan navigasi (Google Maps), filter buka sekarang, obat pengganti, label obat resep, tautan 112, keterangan mode demo, mode gelap, simulasi jam untuk demo.

**Tidak masuk:** login atau akun, panel apotek untuk mengisi stok, reservasi atau pesan antar, pembayaran, notifikasi, alur resep, iOS, banyak bahasa, AI di dalam aplikasi, rute belok demi belok di dalam aplikasi, peta offline.

## 5. Alur pengguna

Tiga layar: **Beranda** (cari) → **Hasil** (daftar apotek) → **Detail** (telepon atau navigasi). Dua panel kecil: pilih lokasi manual, atur radius.

1. Buka aplikasi. Layar Beranda langsung tampil dengan kotak cari dan keyboard terbuka.
2. Aplikasi meminta izin lokasi dengan satu kalimat penjelasan.
3. Pengguna mengetik, muncul saran, lalu memilih satu saran. Atau pengguna mengetuk salah satu chip "Sering dicari" tanpa mengetik. Ketikan bebas tanpa memilih saran tidak diproses.
4. Layar Hasil menampilkan apotek berstok. Apotek terdekat tampil sebagai kartu besar yang sudah berisi tombol Telepon dan Navigasi.
5. Pengguna mengetuk Telepon atau Navigasi langsung dari kartu teratas (membuka dialer atau Google Maps), atau mengetuk apotek lain untuk masuk Detail.
6. Di Detail, pengguna melihat info lengkap dan peta lokasi apotek, lalu memakai tombol Telepon atau Navigasi.

## 6. Fitur dan kriteria selesai

**F1. Beranda pencarian**
Kotak cari di layar pertama, keyboard terbuka otomatis, saran muncul saat mengetik.
Selesai kalau:
- Mengetik "para" menampilkan saran yang memuat Paracetamol.
- Mengetik merek (misalnya "Sanmol") menampilkan merek itu.
- Huruf besar atau kecil tidak berpengaruh.
- Kata yang salah ketik ringan (misalnya "paracetmol") tetap menampilkan saran.
- Di bawah kolom cari ada delapan chip "Sering dicari" (obat bebas). Mengetuk chip langsung membuka layar Hasil untuk obat itu.

**F2. Lokasi**
Selesai kalau:
- Izin diberikan: posisi HP dipakai.
- Izin ditolak atau GPS mati: muncul pilihan area manual dan aplikasi tetap berfungsi. Area yang tersedia: Denpasar, Mangupura, Sanur, Kuta, Nusa Dua, Canggu, Ubud, Gianyar, Tabanan, Semarapura, Bangli, Amlapura, Singaraja, dan Negara.
- Posisi GPS di luar Bali: muncul pesan "Layanan ini baru mencakup Bali. Pilih area untuk melanjutkan." beserta pilihan area manual.

**F3. Hasil pencarian**
Selesai kalau:
- Daftar hanya berisi apotek yang berstok dan memenuhi filter aktif.
- Urutan jarak terdekat ke terjauh.
- Apotek teratas tampil sebagai kartu besar. Labelnya "Terdekat dan buka" bila apotek itu buka. Bila filter dimatikan dan apotek teratas tutup, labelnya "Terdekat" dengan penanda "Tutup".
- Kartu teratas memuat tombol Telepon dan Navigasi. Tombol Navigasi adalah tombol utama.
- Apotek berstok 0 tidak muncul.

**F4. Kartu apotek**
Selesai kalau tiap apotek di Hasil menampilkan nama, jarak, status stok, dan jam buka. Waktu pembaruan stok ("Stok dicek X menit lalu") tampil di kartu teratas dan Detail. Baris biasa hanya menampilkan peringatan bila datanya lama (R8). Angka jumlah stok tidak ditampilkan.

**F5. Detail apotek**
Selesai kalau:
- Tampil alamat, jam buka, status stok obat yang dicari.
- Tombol Telepon membuka dialer dengan nomor apotek, tanpa menelepon otomatis.
- Tombol Navigasi membuka Google Maps ke koordinat apotek.
- Tombol menempel di bagian bawah layar.

**F6. Kondisi khusus**
Selesai kalau tiap kondisi punya tampilan sendiri: memuat, hasil kosong, peta tanpa internet, Navigasi gagal dibuka, izin lokasi ditolak, posisi di luar Bali, obat tidak ditemukan.

**F7. Filter "Buka sekarang"**
Aktif secara default. Selesai kalau mematikan filter menampilkan juga apotek yang sedang tutup, dengan penanda "Tutup".

**F8. Obat pengganti**
Selesai kalau saat hasil kosong, aplikasi menampilkan obat pengganti sesuai aturan R5, dan tidak menampilkan pengganti untuk obat resep.

**F9. Label dan disclaimer**
Selesai kalau lencana "Perlu resep" muncul untuk obat resep, dan satu kalimat disclaimer tetap terlihat di layar Hasil dan Detail.

**F10. Mode gelap**
Selesai kalau tampilan mengikuti pengaturan gelap atau terang sistem HP.

**F11. Simulasi jam (fitur demo, tersembunyi)**
Selesai kalau jam aplikasi bisa diatur manual (contoh 01:00) dan filter buka memakai jam itu.

**F12. Tautan 112**
Selesai kalau Beranda menampilkan tautan "Darurat medis? Telepon 112" dan mengetuknya membuka dialer berisi 112, tanpa menelepon otomatis.

**F13. Keterangan mode demo**
Selesai kalau Beranda menampilkan keterangan kecil bahwa stok adalah simulasi.

**F14. Peta lokasi di Detail**
Selesai kalau:
- Detail menampilkan peta (ubin OpenStreetMap) dengan pin apotek, titik posisi Anda, dan garis merah putus-putus dari posisi Anda ke apotek.
- Keterangan di bawah peta menyebut bahwa garis adalah garis lurus dan jaraknya sama dengan jarak di kartu. Rute jalan didapat lewat tombol Navigasi.
- Tanpa internet, peta diganti pesan "Peta butuh internet" dan alamat tetap tampil. Aplikasi tidak mogok.
- Tombol Telepon dan Navigasi tetap menempel di bawah layar.

**F15. Rute jalan di peta (opsional, dikerjakan paling akhir)**
Selesai kalau garis mengikuti jalan lewat layanan rute publik. Bila layanan gagal, tampilan kembali ke garis lurus dengan keterangan "Rute jalan tidak tersedia". Jarak garis lurus dan jarak rute dilabeli terpisah.

## 7. Aturan bisnis

- **R1 Urutan.** Hanya apotek yang berstok (dan buka, bila filter aktif). Urut jarak naik. Jarak sama: urut nama. Jarak memakai garis lurus, bukan rute jalan.
- **R2 Status stok.** Stok 0: tidak tampil. Stok 1 sampai 5: "Stok terbatas". Stok lebih dari 5: "Tersedia".
- **R3 Jam buka.** Tiap apotek punya jam buka dan tutup, atau penanda 24 jam. Jam yang melewati tengah malam (contoh 18.00 sampai 02.00) dihitung benar. Aplikasi memakai jam HP, kecuali simulasi jam aktif.
- **R4 Radius.** Default 5 km. Bila hasil kosong, tawarkan perluas ke 10 km, lalu 20 km, lalu 50 km, lewat tombol (tidak otomatis).
- **R5 Pengganti.** Muncul hanya bila hasil kosong. Syarat pengganti: zat aktif, kekuatan, dan bentuk sama. Hanya untuk obat bebas.
- **R6 Obat resep.** Tampil dengan lencana "Perlu resep" dan peringatan "Hubungi apotek". Tidak ada pengganti.
- **R7 Pencarian.** Tiap produk punya nama merek dan zat aktif. Mencari nama generik mencakup semua merek dengan zat aktif itu. Mencari merek mencakup merek itu saja. Wajib memilih dari saran.
- **R8 Kesegaran data.** Stok yang diperbarui lebih dari 24 jam lalu menampilkan peringatan "Data lama, hubungi apotek".
- **R9 Disclaimer.** Stok bersifat perkiraan. Aplikasi memakai kata "Tersedia", tidak memakai "pasti ada".
- **R10 Privasi.** Lokasi hanya diproses di HP, tidak dikirim atau disimpan.

## 8. Kebutuhan non-fungsional

- **N1.** Teks besar dan kontras tinggi, bahasa Indonesia sederhana. Kata ganti untuk pengguna: "Anda".
- **N2.** Tombol penting terjangkau satu tangan (bagian bawah layar).
- **N3.** Hasil muncul kurang dari 2 detik pada data dummy.
- **N4.** Aplikasi tidak mogok bila internet atau GPS tidak ada. Daftar apotek tetap tampil tanpa internet karena data lokal. Hanya Navigasi (Google Maps) dan ubin peta di Detail yang butuh internet.
- **N5.** Kode dipisah per lapisan dan memakai prinsip PBO.

## 9. Data

- **Katalog obat:** sekitar 14 sampai 16 produk, delapan di antaranya obat bebas yang ditandai untuk chip "Sering dicari". Mayoritas obat bebas (paracetamol dan beberapa merek, antasida, obat flu, obat batuk, oralit, obat diare, obat maag), 2 sampai 3 obat resep untuk demonstrasi label. Tiap produk: merek, zat aktif, kekuatan, bentuk, kategori (bebas atau resep).
- **Apotek:** 36 apotek, tepat 4 di tiap sembilan kabupaten dan kota Bali (sebaran sengaja diratakan, bukan mengikuti kepadatan asli). Koordinat berasal dari snapshot OpenStreetMap, **nama diganti nama fiktif** (contoh: "Apotek Sehat 1"). Tiap apotek: nama fiktif, alamat, koordinat, telepon, jam buka (atau 24 jam). Alamat, telepon, dan jam buka yang kosong di OSM dilengkapi manual. Di wilayah yang apotek OSM-nya kurang dari 4, titik buatan ditambahkan dan ditandai di data.
- **Stok:** jumlah per apotek per produk, dan waktu pembaruan. Sebagian stok 0, sebagian kecil (1 sampai 5), sebagian banyak.
- **Sumber lokasi:** snapshot OpenStreetMap. Data diambil satu kali lewat Overpass API (kueri `amenity=pharmacy` untuk seluruh Bali), diubah menjadi berkas JSON, dan disimpan di proyek. Aplikasi membaca berkas lokal, jadi demo tidak bergantung pada internet atau server publik.
- **Sumber stok:** dummy buatan sendiri. Tidak ada API gratis untuk stok apotek.
- **Akses data lewat satu antarmuka**, sehingga sumber bisa diganti tanpa mengubah layar.
- **Peta:** ubin OpenStreetMap dimuat dari internet saat Detail dibuka. Tanpa API key.

## 10. Asumsi, batasan, risiko

- **Stok adalah simulasi.** Tidak ada API gratis yang menyediakan stok apotek di Indonesia. Pada sistem nyata, apotek perlu memperbarui stok lewat integrasi atau panel khusus.
- **Stok tidak bisa dijamin akurat.** Karena itu ada waktu pembaruan, peringatan data lama, disclaimer, dan tombol Telepon.
- **Nama apotek fiktif** pada koordinat nyata, supaya aplikasi tidak mengklaim stok toko sungguhan.
- **Jarak garis lurus** bisa berbeda dari jarak tempuh. Garis merah putus-putus di peta juga garis lurus, bukan rute jalan.
- **Data OpenStreetMap** di Indonesia tidak lengkap, terutama jam buka dan telepon. Snapshot dilengkapi manual. Jumlah apotek di tiap kabupaten perlu dicek sebelum snapshot dikunci. Wilayah sepi (Bangli, Jembrana, Karangasem) kemungkinan butuh titik buatan.
- **Waktu pengembangan satu minggu.** Fitur F1 sampai F6 prioritas. F7 sampai F13 dikerjakan setelahnya. F14 (peta) dan F15 (rute jalan) paling akhir, dan dikorbankan lebih dulu bila waktu habis.
- **Aplikasi ini bukan nasihat medis.** Untuk kondisi gawat, hubungi layanan darurat 112.

## 11. Skenario demo

Contoh di bawah, data final ditentukan di berkas dummy. Pengguna berada di Sanur, jam 01.00 (simulasi jam).

- **Skenario A, normal.** Pengguna mencari "Paracetamol". Apotek terdekat yang buka 24 jam dan berstok tampil teratas dengan label "Terdekat dan buka".
- **Skenario B, terdekat kosong.** Pengguna mencari obat yang stoknya 0 di apotek terdekat. Aplikasi melewati apotek itu dan menampilkan apotek berstok berikutnya. Inti manfaat: pengguna tidak datang ke apotek kosong.
- **Skenario C, kosong di mana-mana.** Pengguna mencari satu merek yang habis di semua apotek dalam radius. Aplikasi menawarkan merek lain dengan zat aktif, kekuatan, dan bentuk sama.

Skenario B dan C hanya dijamin dari titik demo (Sanur). Skenario A dijamin dari area mana pun di Bali, karena tiap wilayah punya apotek berstok Paracetamol yang buka pada jam 01.00.

## 12. Di luar versi ini (pengembangan lanjutan)

Pengambilan data OpenStreetMap secara langsung (live) saat aplikasi berjalan, login dan akun, panel apotek untuk memperbarui stok, integrasi dengan sistem apotek, reservasi obat, pesan antar, notifikasi, alur resep, pencarian beberapa obat sekaligus, riwayat pencarian, versi iOS.

## 13. Pertanyaan terbuka

- Nama final aplikasi.
- Daftar final obat dan apotek dummy (dikerjakan di paket data D1 sampai D3 pada `PLAN.md`).
- Jumlah dan kualitas apotek OSM di sembilan kabupaten dan kota Bali (dicek lewat satu kueri sebelum snapshot dikunci).
- Tema: sekarang mengikuti pengaturan HP (F10). Tombol ganti tema manual belum diputuskan.
