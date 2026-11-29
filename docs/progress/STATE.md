# STATE Laurum
Diperbarui: 2026-11-29 | Cabang ui/ai-whatsapp-settings. Rilis privat Laurum 1.1.1+10.

## Checkpoint rilis privat Laurum 1.1.1+10
- APK Android ARM64 berlabel Laurum, paket `com.cashier.laurum`, callback
  `laurum://auth-callback`. Ditandatangani dengan sertifikat uji Laurum untuk
  distribusi privat. SHA-256 APK:
  `1DBA9980395C9C0F8809555B10473F3C8823B5D860D898EDE70AA94BE2C7F3DD`.
- SM-N975F lulus login Google dan daftar email dengan Turnstile pada APK ini.
  Uji kandidat sebelumnya mencakup reset OTP, Antrean, Nota, isolasi data,
  pemulihan database dan Storage, serta tiga peringatan kuota Gmail.
- Data uji Laurum One dibersihkan sebelum distribusi. Konfigurasi Auth dan
  hook email tetap aktif. Lihat [catatan validasi](../plans/keamanan-beta.md).

## Redesign alur reset
Ketiga frame selesai 26-27 Nov 2026 di worktree `laurum-auth-redesign`, rebase
di atas 1703a1c. Lupa Password, Verifikasi Kode, dan Password Baru memakai
AuthScaffold + AuthHero 240 + AuthCard; provider, state, callback, dan kunci tes
tetap. Kotak kode 6 digit digambar dari satu field tersembunyi agar kode 8 digit
lama dan tempel utuh tetap bekerja. Kolom kode tersedia untuk pembaca layar,
dan kode lama dikosongkan setelah pengiriman ulang berhasil. Meter kekuatan dan baris "Chat admin" tidak
dibuat (tidak ada state kekuatan; belum ada nomor admin). Angka "10 menit"
diganti copy tanpa durasi karena mengikuti konfigurasi Supabase. Bukti: golden
`r10_reset`, `r10_recovery_code`, `r10_new_password` diperbarui; tes keyboard
`/lupa-password` dan `/password-baru` hijau. Visual redesign belum diverifikasi manual.

## Sesi aktif
Reset password mengikuti frame Lupa Password, Verifikasi OTP, dan Password Baru.
OTP khusus reset; konfirmasi pendaftaran tetap lewat tautan.
APK 1.1.0+8 terpasang di SM-N975F. Pemilik mengonfirmasi kedua alur berhasil.
Pemilik juga mengonfirmasi email OTP baru berisi enam digit di SM.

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
- Versi 1.1.1+9 di pubspec, header Lainnya, dua tes settings, spec 19.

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
4. Penguatan `wa-status` masih lokal. Produksi tetap memakai v10.

## Blocker
Patch lokal wa-status mencocokkan nama instance sebelum membaca ownerJid;
cloud masih v10. Edge Function 22/22 setelah patch.

Catatan lingkungan: Flutter 3.47.9 dipin di `D:\src\flutter`; 3.50.1 membuat
check_all merah (611 info `material.dart` + 21 tes font). Jangan upgrade tanpa
migrasi ke `material_ui` dan perbaikan tes font.

## Bukti terakhir
- Setelah penggabungan redesain: 123 tes regresi autentikasi, pengaturan,
  dan WhatsApp lulus, termasuk golden. Pemeriksaan arsitektur lulus.
- Cabang redesain: `check_all` lulus 1.426 tes. Empat tes sinkronisasi yang
  dilewati lulus saat dijalankan terpisah dengan Supabase lokal.
- `check_all` hijau 1.427/1.427 tanpa skip dengan Supabase lokal dan dua worker.
- `supabase test db`: 405/405. Edge Function: 22/22.
- Worker: 44 tes workflow, 9 tes logika smoke dan 19 skenario n8n–Supabase lokal.
- Auth lokal: tautan pendaftaran, email OTP lewat Mailpit, login sandi baru,
  dan penolakan OTP saat dipakai ulang. Tes terarah 72/72.
- Auth cloud: SMTP dan callback aktif. Panjang OTP 8 -> 6 diverifikasi baca ulang.
- Keamanan dasar: kredensial yang diperiksa tidak ditemukan di file terlacak
  atau APK debug; npm audit untuk tool Supabase mencatat 0 advisory.
