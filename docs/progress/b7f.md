# B7f - Penautan WhatsApp di aplikasi

Ruang lingkup: layar Hubungkan WhatsApp memakai `wa-connect`/`wa-status` sungguhan,
mode Kode QR | Nomor telepon (kode pasangan), dan tombol Putuskan koneksi memakai
`wa-disconnect`. Build dummy tetap memakai gateway palsu.

## Perubahan lokal (sudah, tanpa cloud)

- `whatsappLinkGatewayProvider` + `FakeWhatsappLinkGateway` (build dummy/tes).
- `SupabaseWhatsappLinkGateway` (features/proposals/data) memanggil tiga fungsi.
- `whatsappConnectionProvider` membaca `wa-status` saat start dan memakai
  `wa-disconnect` saat pemilik memutuskan koneksi.
- Edge Function baru `wa-disconnect` (logout instance Evolution lalu RPC
  `set_wa_connection_status` -> `terputus`), terdaftar di `supabase/config.toml`.
- Tes: handler `wa-disconnect` (4), state penautan, Section, keyboard 300 dp, golden
  `whatsapp_waiting`/`whatsapp_connected`.
- 26 Nov 2026: `wa-status` mengembalikan `phone` (opsional) dari Evolution; kartu
  Pengaturan AI menampilkan nomor WhatsApp terhubung, bukan nomor usaha.

## Langkah pemilik ke cloud (urutan)

Status 24 Nov 2026: `wa-disconnect` sudah di-deploy dan terverifikasi ACTIVE v1.
`wa-connect` dan `wa-status` juga ACTIVE. Pada 26 Nov 2026, pemilik melaporkan
putus koneksi berhasil dari aplikasi, dan status instance Evolution terverifikasi `close`.
Pemilik juga mengonfirmasi taut ulang dan penerimaan rekomendasi setelahnya. GATE B7f lulus.

1. Deploy fungsi baru dari mesin pemilik (rahasia sudah ada dari B7e, jangan diubah):
   `npx supabase functions deploy wa-disconnect --project-ref <ref>`
2. Pastikan `EVOLUTION_URL` dan `EVOLUTION_API_KEY` masih terpasang untuk fungsi ini
   (warisan secret project; tidak perlu disetel ulang).
3. Periksa: `wa-status` tetap ACTIVE; `wa-disconnect` muncul ACTIVE versi 1.
4. Uji di HP: buka Pengaturan AI & WhatsApp -> Putuskan koneksi; status berubah ke
   belum/terputus dan instance Evolution berstatus close.
5. (26 Nov 2026) Deploy ulang `wa-status` agar mengembalikan `phone`:
   `npx supabase functions deploy wa-status --project-ref <ref>`. Tanpa deploy ini
   status tetap benar, tetapi nomor terhubung belum tampil.
   v10 kemudian terverifikasi aktif dan nomor cocok pada APK 1.0.6+7 di SM.
   Penguatan lokal berikutnya memvalidasi nama instance dan JID nomor.

## Membatalkan

- Hapus fungsi `wa-disconnect` di dashboard (atau `functions delete wa-disconnect`).
- Aplikasi aman: pemanggilan gagal mengembalikan `false` dan status tidak berubah.

## Catatan

- `verify_jwt=false` disengaja; handler memverifikasi bearer lewat `/auth/v1/user`.
- Tidak ada nilai rahasia, URL tunnel, atau kunci yang ditulis di berkas ini.
