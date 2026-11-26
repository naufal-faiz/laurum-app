# 27 - Pengaturan AI & WhatsApp
Rute: /lainnya/ai | Prompt: 80 (kelompok pengaturan/koneksi)
Frame FigCraft: Pengaturan AI & WhatsApp (4294970243), Terputus (4294970418).
Template: SubScaffold dengan tombol kembali, judul bersama, dan indikator sinkron.
Komposisi: SectionHeader, NoticeAi, AiConnectionSection, AiPreferencesSection,
MenuRow Riwayat usulan AI. Tidak ada navbar bawah atau avatar profil.
AiConnectionSection: AppCard status/nomor WhatsApp terhubung, Uji koneksi, Putuskan koneksi
(destructiveOutline) atau Hubungkan WhatsApp bila terputus.
AiPreferencesSection: ToggleRow Baca pesan WhatsApp, Abaikan pesan grup,
Deteksi permintaan batal (bawaan aktif); AppCard privasi dan retensi 30 hari.
Provider: aiSettingsProvider, whatsappConnectionProvider.
Nomor WhatsApp terhubung berasal dari `wa-status` (Evolution) dan memakai
Formatters.telepon; nomor usaha tidak ditampilkan di kartu ini.
Putus koneksi melalui ConfirmModal; batal menjaga koneksi, konfirmasi memperbarui status akun.
Uji koneksi memeriksa status di halaman ini. Saat menunggu, AppLoader Laurum menggantikan ikon.

## Paritas redesign

| Butir | Tampilan atau aksi |
| --- | --- |
| Status WhatsApp, nomor terhubung, status sinkron | AppBadge, nomor terformat, SyncIndicator |
| Terhubung, terputus | Aksi berdampingan saat terhubung; Hubungkan WhatsApp saat terputus |
| Pemeriksaan status | Ikon Uji koneksi, loader selama pemeriksaan, pesan saat gagal |
| Putus koneksi | Konfirmasi dan callback lama |
| Pembacaan AI, grup, pembatalan, notis dan privasi | Toggle dan keterangan yang sama |
| Riwayat dan jumlah per status | MenuRow dan rute lama |
| Kembali | Tombol header, kembali ke Lainnya bila halaman dibuka langsung |

## Selisih desain

Header mengikuti permintaan pengguna dengan tombol kembali dan tanpa avatar. Ikon Uji koneksi dan tombol Putuskan koneksi berdampingan. Loader menggantikan ikon saat pemeriksaan berlangsung.
Toggle menyimpan preferensi lokal dummy, belum mengendalikan worker AI nyata.
Retensi adalah keterangan rancangan, belum menjalankan penghapusan pesan sungguhan.
Verifikasi: kembali, loader dan status, toggle, batal/putus/sambung, golden terhubung/terputus, 320 px/teks 2x.
Perangkat Android/iOS dan TalkBack/VoiceOver belum diuji untuk layar ini.


## Audit penyelesaian UI - prompt 100
Rute terkait diperiksa pada 320 px dan skala teks 1,3; sheet input tetap melalui tes keyboard 300 dp.
State relevan dan selisih terakhir terhadap .pen dirangkum pada [audit akhir UI](../../progress/fase-ui.md).
APK Android menjalani smoke perangkat; ini tidak menyatakan semua alur layar diuji manual. iOS dan integrasi produksi belum diuji.
