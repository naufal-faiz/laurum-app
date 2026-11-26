# 28 - Hubungkan WhatsApp
Rute: /lainnya/ai/hubungkan | Prompt: 80 (kelompok pengaturan/koneksi)
Frame FigCraft: Hubungkan WhatsApp (4294970592). Template: SubScaffold dengan header bersama dan tombol kembali.
Komposisi: peringatan nomor usaha, pemilih mode, panel kode dan status, aksi koneksi, notis AI dengan varian label.
Provider: whatsappLinkProvider, whatsappConnectionProvider.
| Paritas | Tampilan atau aksi |
| --- | --- |
| QR | Loader dan teks saat memuat; gambar QR yang diterima berukuran hingga 256 dp |
| Nomor telepon | Ikon telepon, keyboard nomor, contoh format lokal, permintaan kode |
| Kode pasangan | Tampil `XXXX - XXXX`; Salin kode menyalin kode tanpa pemisah |
| Periksa koneksi | Loader dan status Menghubungkan selama permintaan manual; polling tetap senyap |
| Kedaluwarsa dan error | Pesan keadaan dan aksi muat ulang atau coba lagi |
| Terhubung | Centang di dalam lingkaran hijau, animasi skala satu kali dan Kembali ke pengaturan |
| Kembali | Tombol header, dengan fallback ke Pengaturan AI |

Selisih FigCraft: pilihan nomor telepon, pemformatan dan aksi salin kode, serta loader sesuai permintaan pengguna. Timer mengikuti durasi dari gateway dan berhenti setelah tersambung atau halaman dibuang.
Risiko rancangan (PRD B bagian 12): perangkat tertaut lewat QR adalah jalur tidak
resmi yang berisiko ketentuan/pemblokiran nomor; rilis publik perlu keputusan
WhatsApp Business Platform/Cloud API.
Verifikasi: menunggu/terhubung/kedaluwarsa/ulang, golden, 320 px/teks 2x.
Pengguna mengonfirmasi rekomendasi baru, pembaruan, dan pembatalan lewat WhatsApp setelah migrasi autentikasi per instance. Animasi baru belum diuji di perangkat.


## Audit penyelesaian UI - prompt 100
Rute terkait diperiksa pada 320 px dan skala teks 1,3; sheet input tetap melalui tes keyboard 300 dp.
State relevan dan selisih terakhir terhadap .pen dirangkum pada [audit akhir UI](../../progress/fase-ui.md).
APK Android menjalani smoke perangkat; ini tidak menyatakan semua alur layar diuji manual. iOS dan integrasi produksi belum diuji.
