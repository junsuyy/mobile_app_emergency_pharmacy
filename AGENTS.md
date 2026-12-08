# AGENTS: aturan kerja untuk agen

Proyek: ApotekDarurat (nama kerja), aplikasi Flutter untuk mencari apotek berstok. Tugas kuliah PBO.

## Dokumen yang dibaca

`PRD.md` (apa), `DESIGN.md` (tampilan), `ARCHITECTURE.md` (susunan kode), `PLAN.md` (slice). Bila dua dokumen bertentangan atau ada yang tidak jelas, **berhenti dan tanya**. Jangan memilih sendiri.

## Aturan kerja

1. Kerjakan **satu slice** yang ditunjuk. Jangan mengerjakan slice lain.
2. Beri **rencana singkat** dulu. Tunggu persetujuan sebelum menulis kode.
3. Ubah **hanya file yang diizinkan** di slice itu. Slice D1 sampai D3 boleh membuat skrip di `tools/` dan mengisi `assets/data/`. Bila butuh file lain, minta izin dan jelaskan alasannya.
4. Jangan mengubah `PRD.md`, `DESIGN.md`, `ARCHITECTURE.md`, atau `PLAN.md` kecuali diminta.
5. Jangan menambah package di luar `geolocator` dan `url_launcher`. Pengecualian: `flutter_map` dan `latlong2` hanya boleh ditambah di slice S6b. Permintaan rute OSRM di S6c memakai `dart:io`. Bila yakin butuh package lain, tanya dulu.
6. Untuk package dan konfigurasi Android, baca dokumentasi resminya di pub.dev. Jangan menebak versi atau pengaturan dari ingatan.
7. Minta persetujuan sebelum menjalankan perintah terminal yang menghapus atau menimpa file, atau mengubah pengaturan sistem.
8. Jangan melakukan `git commit`. Pengguna yang commit setelah validasi.
9. Jangan menaruh kunci API atau data pribadi di kode.

## Aturan kode

- Lapisan: `ui → controllers → services → data → domain`. Lapisan bawah tidak mengimpor lapisan atas.
- `domain`, `data`, dan `services` tidak mengimpor Flutter (kecuali `rootBundle` di `JsonAssetDataSource`).
- `flutter_map` dan `latlong2` hanya diimpor di `lib/ui`. Permintaan ubin peta wajib mengisi identitas aplikasi sesuai kebijakan ubin OSM.
- Tidak ada aturan bisnis di widget. Layar hanya menampilkan state dan meneruskan aksi.
- Angka aturan (batas stok, langkah radius, data lama, kotak batas Bali) hanya ada di `AppRules`.
- Nama class, method, dan variabel memakai bahasa Inggris. Semua teks yang dilihat pengguna memakai bahasa Indonesia, dengan kata ganti "Anda".
- Tiap class diberi satu komentar singkat yang menyebut konsep PBO yang dipakainya (encapsulation, inheritance, abstraction, atau polymorphism).
- Class model memakai field `final` dan validasi di constructor.
- Tanpa `ThemeData` bawaan Flutter. Warna dan font dari token `DESIGN.md` bagian 3. Jangan menulis kode warna langsung di widget.
- Ikuti larangan visual `DESIGN.md` bagian 8.

## Setelah selesai, laporkan

1. Daftar file yang dibuat atau diubah.
2. Cara menguji di HP (langkah dan hasil yang diharapkan), atau perintah `flutter test`.
3. Hal dari kriteria selesai yang belum dikerjakan atau belum yakin.
4. Keputusan yang diambil di luar spek (bila ada).
5. Tiga pertanyaan yang mungkin diajukan dosen tentang kode slice ini, tanpa jawabannya.

<!-- antislop:start -->
## antislop
For UI, copy, people, mobile layout, or code comments work, read these installed skill files directly (use these paths even if a same-named global skill exists):
- Core filter, always on: `antislop`: `.agents/skills/antislop/SKILL.md`
- Code comments: `antislop-code`: `.agents/skills/antislop-code/SKILL.md`
- Mobile / responsive: `antislop-layoutmobile`: `.agents/skills/antislop-layoutmobile/SKILL.md`
- UI / visual: `antislop-ui`: `.agents/skills/antislop-ui/SKILL.md`
Before starting, follow the core's "Two Usage Modes" section in strict order: explicit session instruction first, then global preference, then ask. A session instruction always wins. For a resolved mode, say `antislop active: <mode> (session override).` or `antislop active: <mode> (global preference).` once before presenting findings or making edits, using the actual mode and source. Acknowledging the user's request without naming the source does not replace this notice.
Only an explicit choice of antislop during or after selects a session mode. A request to review, audit, or avoid file edits does not select a mode; read the global preference in that case. Another skill's mode does not select antislop's mode.
If the mode is unresolved, ask during/after and end the response; wait for the answer before any UI review, planning, or concept. For read-only tasks, put the active-mode notice only at the start of the final answer, never in progress messages. For editing tasks, announce before the first edit and omit it from the final answer.
To update antislop later: `npx antislop-ai --update`, or run `npx antislop-ai` and pick Overwrite them.
<!-- antislop:end -->
