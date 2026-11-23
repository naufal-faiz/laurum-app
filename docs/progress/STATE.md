# STATE Laurum
Diperbarui: 2026-11-23 | Cabang ai-whatsapp. Mode Integrasi AI WhatsApp.

## Sesi aktif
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

## Belum di-commit
`android/gradle.properties`, `android/settings.gradle.kts` (perbaikan toolchain AGP
9.1.1 dari sesi setup, bukan B7f).

## Langkah berikutnya
1. GATE B7f: pemilik deploy `wa-disconnect` (docs/progress/b7f.md) lalu uji di HP.
2. Uji asap penautan butuh HP Android fisik (adb kosong).

## Blocker
Tidak ada blocker kode. Deploy cloud dan uji asap di HP adalah tindakan pemilik.

Catatan lingkungan: Flutter 3.50.1 (rilis 18 Nov 2026) membuat check_all merah
(611 info `material.dart` deprecated + 21 tes font-relayout). SDK dipin ke **3.47.9**
di `D:\src\flutter` (tag 3.47.9; 3.50.1 = `ae9b586f34a`). Jangan upgrade tanpa
migrasi ke `material_ui` dan perbaikan tes font tersebut.

## Bukti terakhir
- check_all: SEMUA HIJAU (1409 lulus, 4 skip) di Flutter 3.47.9.
- npm test --prefix supabase: 21/21 (delete-account 6, wa-connect 6, wa-status 5,
  wa-disconnect 4).
- supabase test db: 405/405.
