# STATE Laurum
Diperbarui: 2026-11-26 | Cabang ui/ai-whatsapp-settings. Versi aplikasi 1.0.4+5.

## Sesi aktif
Pengaturan AI & WhatsApp, frame 4294970243 dan 4294970418, dasar `389c189`.
Header bersama dengan tombol kembali, tanpa navbar dan avatar. Ikon Uji koneksi dan Putuskan koneksi sebaris; ikon berubah menjadi loader Laurum selama pemeriksaan status.
Tes terarah 10/10 dan golden 5/5 lulus. `check_all` berhenti pada dua golden COD 320 px karena perubahan navbar yang sudah ada. Visual belum diverifikasi manual di perangkat.
Hubungkan WhatsApp, frame 4294970592. QR adaptif hingga 256 dp, loader untuk muat kode dan pemeriksaan, input telepon serta salin kode. Analisis, `check_arch`, dan 16 tes terarah lulus. Hot restart Samsung berhasil; alur penautan WhatsApp asli belum diuji ulang.

## Sesi B7 selesai
B7f UI penautan WhatsApp: layar Hubungkan WhatsApp memakai `wa-connect`/`wa-status`,
mode Kode QR | Nomor telepon, dan Putuskan koneksi memakai `wa-disconnect`.
Basis 7b5cf58; worker infra 26c497d.

## Status irisan
- `WhatsappLinkGateway` (abstract + `FakeWhatsappLinkGateway`) di core/services;
  `SupabaseWhatsappLinkGateway` di features/proposals/data; provider di
  service_providers; `main.dart` memakai gateway nyata saat realAuth.
- `whatsappConnectionProvider`: baca `wa-status` saat start, `disconnect` lewat
  `wa-disconnect`; `setConnected` tetap untuk tes/dummy.
- `whatsappLinkProvider`: mode qr|phone, `refresh` -> `wa-connect`, kedaluwarsa 60 dtk,
  polling `wa-status` 3 dtk, pesan nomor kosong/tidak valid; pindah ke QR memuat QR baru.
- Section: SegmentedControl, AppTextField nomor, `Image.memory` QR, kode pasangan,
  BannerMessage error, AppButton per status.
- `wa-disconnect`: handler + index + 4 tes + config.toml; docs/progress/b7f.md.
- PARITY.md: empat baris aksi penautan.

## Keputusan pengguna terbaru
- Kode pasangan dan QR berjalan bersamaan (seperti WhatsApp Web).
- SHA-1 debug Google OAuth sudah didaftarkan pemilik.

## Langkah berikutnya
- Build debug pembaruan form berjalan di SM-N975F. Uji koreksi alamat lewat WhatsApp dengan detail usulan tetap terbuka. Tes terarah lulus 35/35.
- Nama form mengutamakan kontak HP jika izin sudah diberikan, lalu pelanggan Laurum, lalu nama dari rekomendasi. Cadangan nama profil WhatsApp di sumber workflow infra menunggu publikasi di n8n.

Perbaikan notifikasi: `wa-connect` membuat instance Evolution dengan `readMessages: false`.
Pemilik deploy `wa-connect` dan menonaktifkan Read Messages pada instance yang sudah aktif,
lalu uji notifikasi dan rekomendasi dengan satu pesan masuk dari HP lain.

1. GATE B7f: `wa-disconnect` sudah ACTIVE v1 di Supabase produksi pada 24 Nov 2026.
2. GATE B7f lulus pada 26 Nov 2026: pemilik menguji putus koneksi, taut ulang, dan masuknya rekomendasi. Status Evolution saat putus terverifikasi `close`.
3. B7g: pemilik menerima hasil manual buat, perbarui (termasuk koreksi alamat), dan tarik rekomendasi, lalu melanjutkan ke B7h. Belum ada benchmark akurasi berlabel.
4. B7h lulus pada 26 Nov 2026. Pemilik mengonfirmasi isolasi rekomendasi dua akun dan dua nomor WhatsApp pada RMX3710 dan SM-N975F, termasuk setelah bertukar akun. Bukti otomatis: 19 skenario n8n–Supabase lokal, 405 tes SQL, dan 13 tes terarah penautan lulus. Riwayat eksekusi n8n sudah dinonaktifkan kembali.

## Blocker
Tidak ada blocker untuk menutup sesi B7.

Catatan lingkungan: Flutter 3.50.1 (rilis 18 Nov 2026) membuat check_all merah
(611 info `material.dart` deprecated + 21 tes font-relayout). SDK dipin ke **3.47.9**
di `D:\src\flutter` (tag 3.47.9; 3.50.1 = `ae9b586f34a`). Jangan upgrade tanpa
migrasi ke `material_ui` dan perbaikan tes font tersebut.

## Bukti terakhir
- Audit form usulan: konfirmasi usang ditolak sebelum transaksi menulis order; layanan hasil sinkronisasi mengisi form sampai pemilik memilih sendiri. `check_all` hijau dan 27 tes terarah lulus.
- APK debug `lib/main.dart` dengan `.env.local` berhasil dibangun memakai Flutter
  3.47.9 dan dua worker Gradle, dipasang lewat ADB di SM-N975F, lalu
  `MainActivity` terkonfirmasi aktif di layar.
- check_all: SEMUA HIJAU (1409 lulus, 4 skip) di Flutter 3.47.9.
- npm test --prefix supabase: 21/21 (delete-account 6, wa-connect 6, wa-status 5,
  wa-disconnect 4).
- supabase test db: 405/405.
