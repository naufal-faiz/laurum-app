# STATE Laurum
Diperbarui: 2026-11-26 | Cabang ui/ai-whatsapp-settings. Versi aplikasi 1.0.6+7.

## Sesi aktif
Riwayat usulan AI memakai header detail bersama tanpa navbar bawah.
Pembaruan sebelumnya tersimpan di commit 3d82374.

Perbaikan Pengaturan AI & WhatsApp: kartu koneksi menampilkan nomor WhatsApp
terhubung dari `wa-status` (Evolution `fetchInstances.ownerJid`), bukan nomor usaha.
`wa-status` mengembalikan `phone` opsional; aplikasi menyimpannya di
`whatsappConnectionProvider` (`connected`, `phone`). Nomor hanya tampil saat terhubung.
`wa-status` v10 aktif di Supabase cloud dan sumber handler cocok dengan repo.
APK debug 1.0.6+7 terpasang dan berhasil dibuka di SM-N975F.

## Status irisan
- `WaStatusResult.phone`; `FakeWhatsappLinkGateway.phone` untuk dummy/tes.
- `whatsappConnectionProvider` bertipe `({bool connected, String? phone})`;
  `apply(status, phone:)`, `refresh` meneruskan `result.phone`, putus mengosongkan.
- `AiConnectionSection`: label "Nomor WhatsApp terhubung" hanya saat terhubung;
  nomor usaha tidak lagi ditampilkan di kartu ini.
- `wa-status`: `phone` dari `ownerJid`, kegagalan lookup tidak menggagalkan status.
- Dokumen: spec 27, plan B7 addendum, b7f langkah deploy, STATE.
- Versi 1.0.6+7 di pubspec, header Lainnya, dua tes settings, spec 19.

## Keputusan pengguna terbaru
- Nomor WhatsApp terhubung boleh berbeda dari nomor usaha; tampilkan yang terhubung.
- Kode pasangan dan QR berjalan bersamaan (seperti WhatsApp Web).
- SHA-1 debug Google OAuth sudah didaftarkan pemilik.

## Langkah berikutnya
1. Pemilik mengonfirmasi nomor di SM-N975F pada 1.0.6+7 sesuai tautan dari RMX.
   Status lintas perangkat terbaca dan kedua usulan WhatsApp masuk.
2. B7h lulus pada checkpoint 389c189. Benchmark akurasi B7g masih terbuka.
3. B5 cetak fisik 58 mm sudah berulang kali berhasil menurut pemilik. 80 mm
   ditunda karena alat belum tersedia. Play Store dan Pro di luar tahap ini.
4. Alur email pada aplikasi belum lulus uji perangkat. Backend lokal lulus uji
   email konfirmasi dan reset via Mailpit. FigCraft memakai OTP 6 digit untuk
   reset; cakupan OTP untuk pendaftaran masih perlu keputusan pemilik.

## Blocker
Alur email produksi di aplikasi belum lulus uji perangkat.
Patch lokal wa-status mencocokkan nama instance sebelum membaca ownerJid;
cloud masih v10. Edge Function 22/22 setelah patch.

Catatan lingkungan: Flutter 3.47.9 dipin di `D:\src\flutter`; 3.50.1 membuat
check_all merah (611 info `material.dart` + 21 tes font). Jangan upgrade tanpa
migrasi ke `material_ui` dan perbaikan tes font.

## Bukti terakhir
- `check_all` hijau: 1.422/1.422, tanpa skip, dengan Supabase lokal.
- `supabase test db`: 405/405. Edge Function: 22/22.
- Worker: 44 tes workflow, 9 tes logika smoke dan 19 skenario n8n–Supabase lokal.
- Auth lokal: pendaftaran, konfirmasi lewat Mailpit, reset dan login sandi baru.
- Keamanan dasar: kredensial yang diperiksa tidak ditemukan di file terlacak
  atau APK debug; npm audit untuk tool Supabase mencatat 0 advisory.
