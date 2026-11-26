# STATE Laurum
Diperbarui: 2026-11-26 | Cabang ui/ai-whatsapp-settings. Versi aplikasi 1.0.5+6.

## Sesi aktif
Perbaikan Pengaturan AI & WhatsApp: kartu koneksi menampilkan nomor WhatsApp
terhubung dari `wa-status` (Evolution `fetchInstances.ownerJid`), bukan nomor usaha.
`wa-status` mengembalikan `phone` opsional; aplikasi menyimpannya di
`whatsappConnectionProvider` (`connected`, `phone`). Nomor hanya tampil saat terhubung.
Deploy ulang `wa-status` di cloud agar nomor muncul (langkah di docs/progress/b7f.md).

## Status irisan
- `WaStatusResult.phone`; `FakeWhatsappLinkGateway.phone` untuk dummy/tes.
- `whatsappConnectionProvider` bertipe `({bool connected, String? phone})`;
  `apply(status, phone:)`, `refresh` meneruskan `result.phone`, putus mengosongkan.
- `AiConnectionSection`: label "Nomor WhatsApp terhubung" hanya saat terhubung;
  nomor usaha tidak lagi ditampilkan di kartu ini.
- `wa-status`: `phone` dari `ownerJid`, kegagalan lookup tidak menggagalkan status.
- Dokumen: spec 27, plan B7 addendum, b7f langkah deploy, STATE.
- Versi 1.0.5+6 di pubspec, header Lainnya, dua tes settings, spec 19.

## Keputusan pengguna terbaru
- Nomor WhatsApp terhubung boleh berbeda dari nomor usaha; tampilkan yang terhubung.
- Kode pasangan dan QR berjalan bersamaan (seperti WhatsApp Web).
- SHA-1 debug Google OAuth sudah didaftarkan pemilik.

## Langkah berikutnya
1. Deploy ulang `wa-status` ke Supabase cloud (lihat b7f langkah 5).
2. Buka Pengaturan AI & WhatsApp di HP, pastikan nomor yang tampil = nomor WA terhubung.
3. Lanjutkan B7g/B7h sesuai plan; belum ada benchmark akurasi berlabel.

## Blocker
Tidak ada.

Catatan lingkungan: Flutter 3.47.9 dipin di `D:\src\flutter`; 3.50.1 membuat
check_all merah (611 info `material.dart` + 21 tes font). Jangan upgrade tanpa
migrasi ke `material_ui` dan perbaikan tes font.

## Bukti terakhir
- `flutter analyze` (path yang berubah): bersih.
- `flutter test` terarah: 12/12 (ai_sections, ai_settings_state, ai_settings_pages);
  golden ai_settings/ai_settings_disconnected + lainnya lulus.
- `npm test --prefix supabase`: 22/22 (wa-status 6).
- `supabase test db`: 405/405 (terakhir, tidak berubah).
- `check_all`: 1412 lulus, 4 skip, 6 gagal di luar perubahan ini (golden ikon,
  settings R4, COD 320 px, dan tes keyboard WhatsApp yang memakai gateway dummy
  terhubung); wip redesign belum di-commit.
