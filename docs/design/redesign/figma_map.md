# Peta Layar ke Frame Figma (Redesign UI Laurum)

Dokumen ini memetakan spec layar di `docs/design/screens/` ke frame Figma/FigCraft.
Sesuai aturan UI-4 di `AGENTS.md`: frame diisi oleh pengguna per sesi (dilarang menebak frame).

| Layar | Frame Figma | Status | Selisih |
|---|---|---|---|
| `01-beranda.md` (01 — Beranda) | `LAURUM · Beranda` (ID: 281) | Koreksi 013 selesai; check_all hijau; Android diperiksa | Header tetap di AppBar, padding 16, layanan teratas, font lebih besar, banner lebih renggang; lihat spec |
| `01-antrean-beranda.md` (01 — Antrean) | `LAURUM · Antrean` (ID: 408) | 015/016 selesai; check_all hijau; Android diperiksa | Ringkasan dirapatkan, subjudul primary, modal di atas nav; loader pada gate lokal (014/017); dua preview AI dan seluruh aksi lama tetap |
| Header bersama025 (Antrean/Pelanggan/Lainnya) | Arahan pengguna12 Nov2026; LAURUM + judul + subjudul | SELESAI; check_all1135 lulus,1skip; hasil diterima,commit diizinkan | AppPageHeader dan slot intrinsik RootScaffold; Beranda/default lama tetap |
| Gate Membuka data lokal (lib/app.dart) | Tanpa frame khusus; aset loader dan instruksi eksplisit pengguna 11 Nov, proposal 017 | 017 selesai; check_all hijau; Android diperiksa | Loader terpusat + judul/deskripsi; satu tahap sampai data awal siap |
| Nav bawah global (semua tab) | `LAURUM · Beranda` Nav Bawah (ID: 388) dan `LAURUM · Antrean` Nav Bawah (ID: 494) | Selesai (kode) | Laporan diganti Beranda; ikon lama dipertahankan |
| `02-buat-transaksi.md` (02 - Buat Transaksi) | `LAURUM · Buat Transaksi` (ID: 691) + `Layanan Dipilih` (ID: 752) | Selesai; check_all hijau | Pasangan disetujui; bayar di langkah lama; sampah + edit berat, impor kontak dan gap atas dirapatkan |
| `03-pilih-layanan.md` (03 - Pilih Layanan) | | Menunggu | |
| `04-input-berat.md` (04 - Input Berat) | | Menunggu | |
| `05-tambah-pelanggan-cepat.md` (05 - Tambah Pelanggan Cepat) | | Menunggu | |
| `06-printer-struk.md` (06 - Printer dan Struk) | | Menunggu | |
| `07-pembayaran.md` (07 - Pembayaran) | `LAURUM · Pembayaran` (ID: 1146) | Selesai; check_all hijau; menunggu tinjauan | Total biru, pilihan metode per baris; footer Kembali/Konfirmasi pembayaran satu baris; tabungan/aksi lama tetap; lihat spec 07 |
| `08-nota-tersimpan.md` (08 - Nota Tersimpan) | `LAURUM · Struk Pembayaran` (ID: 4294967599) | Selesai; check_all hijau; siap ditinjau bersama pembayaran | Empat aksi Selesai/WhatsApp/Unduh/Cetak dan PDF nyata; teks besar responsif; snapshot desain 1; lihat spec 08 |
| `09-detail-order.md` (09 - Detail Order) | `LAURUM · Detail Order` (ID: 612) | Persiapan 018–020 disetujui | Komponen bersama dahulu; seluruh mode/status/COD/aksi lama tetap |
| `10-edit-order.md` (10 - Edit Order) | | Menunggu | |
| `12-daftar-pelanggan.md` (12 - Pelanggan - Daftar Pelanggan) | `LAURUM · Pelanggan` (ID: 4294969460) | 027 + revisi10/Lihat semua selesai; check_all1222lulus/2skip | Awal10; Lihat semua; ikon impor dan teks kecil; DP/Sisa tetap; lihat spec12 |
| `13-detail-pelanggan.md` (13 - Detail Pelanggan & Tabungan) | `LAURUM · Detail Pelanggan` (ID: 4294969558) | 028 selesai; check_all1244lulus/2skip; menunggu tinjauan | Profil biru/statistik2×2 responsif/riwayat ringkas; font0,85–2× diuji; Lihat semua disetujui; lihat spec13 |
| `14-edit-pelanggan.md` (14 - Edit Pelanggan) | | Menunggu | |
| `15-setor-tabungan.md` (15 - Setor Tabungan) | | Menunggu | |
| `16-riwayat-tabungan.md` (16 - Riwayat Tabungan) | | Menunggu | |
| `19-pengaturan-akun.md` (Lainnya) | `LAURUM · Lainnya` (ID: 4294968100) | 024 selesai; check_all hijau; menunggu tinjauan | Menu padat, ikon boxed, akun rapat, Laporan ke /laporan; kartu Beranda membuka laporan mingguan |
| `17-impor-kontak.md` (17 - Impor Kontak HP) | | Menunggu | |
| `18-daftar-piutang.md` (18 - Daftar Piutang) | | Menunggu | |
| `18-laporan-ringkasan.md` (18 - Laporan - Ringkasan) | `LAURUM · Laporan` (ID:4294968337) | 029 selesai; check_all hijau1291tes/2skip; menunggu tinjauan | Bulanan tanpa grafik; Masuk/Keluar, gradasi cerah hari/minggu; lihat STATE/spec18 |
| `18-laporan-ringkasan.md` (Pilih tanggal) | `LAURUM · Laporan · Pilih Tanggal` (ID:4294968452) | 030 selesai; check_all hijau1291tes/2skip; menunggu tinjauan | Popup tengah, Dari/Ke, kalender, Reset/Terapkan; batas tanggal/semantik range tetap |
| `19-pengaturan-akun.md` (19 - Pengaturan dan Akun) | | Menunggu | |
| `20-daftar-layanan.md` (20 - Daftar Layanan) | `LAURUM · Daftar Layanan` (ID: 4294969685) | Frame dibuat 14 Nov2026; menunggu tinjauan | Kartu layanan ringkas (ikon, nama/jenis, switch; harga/satuan + durasi), pencarian, footer Tambah layanan; lihat spec20 |
| `21-form-layanan.md` (Tambah layanan) | `LAURUM · Tambah Layanan` (ID:4294968237) | 031 selesai; check_all hijau1314tes/2skip; menunggu tinjauan | Pratinjau reaktif, kartu informasi/durasi, prefix Rp dan footer responsif; Edit tetap |
| `22-info-usaha.md` (22 - Info Usaha) | `LAURUM · Info Usaha` (ID: 4294968909) | Desain 17 Nov 2026 diterapkan di kode; golden ditambahkan | Pratinjau struk reaktif, kartu Detail Usaha, banner catatan simpan; field, validasi, dan helper lama tetap |
| `23-daftar-pengeluaran.md` (23 - Daftar Pengeluaran) | `LAURUM · Pengeluaran` (ID 4294969797), x 2200 y 5302 | Desain 16 Nov 2026 diterapkan di kode; golden diperbarui; menunggu tinjauan | Header detail + tombol kembali, 3 sub-card kategori terbesar, tautan Laporan, FAB kanan bawah, tanpa nav; DateGroupHeader lama membungkus 2 baris; lihat spec 23 |
| `24-catat-pengeluaran.md` (24 - Catat Pengeluaran) | `LAURUM · Catat Pengeluaran` (ID 4294969900), x 2620 y 5302 | Desain 16 Nov 2026 diterapkan di kode; golden diperbarui; menunggu tinjauan | Nominal tidak dapat diketuk (input hanya numpad), nominal + numpad dalam kartu, rincian satu kartu, footer Batal + Simpan; numpad bersama lebih tinggi dari frame; lihat spec 24 |
| `25-detail-usulan-ai.md` (25 - Detail Usulan AI) | `LAURUM · Detail Usulan AI` (ID: 512) | Selesai 018-020 | Android + keyboard diperiksa; 1060 tes lulus; tanpa fitur berat/jadwal baru |
| `26-riwayat-usulan-ai.md` (26 - Riwayat Usulan AI) | | Menunggu | |
| `27-pengaturan-ai.md` (27 - Pengaturan AI & WhatsApp) | 4294970243, 4294970418 | Dibaca | Header kembali; ikon Uji koneksi memakai loader Laurum. |
| `28-hubungkan-whatsapp.md` (28 - Hubungkan WhatsApp) | 4294970592 | Dibaca | Loader QR dan pemeriksaan, mode telepon dan salin kode. |
| `29-masuk-google.md` (29 - Masuk email/password dan Google) | `LAURUM · Masuk` (ID: 4294968692) | Selesai (kode) | Hero + kartu + fitur bar statis; back button dihapus; T&C ditunda |
| `30-sinkronisasi.md` (30 - Sinkronisasi) | | Menunggu | |
| `31-daftar.md` (31 - Daftar dan Cek email) | `LAURUM · Daftar` (ID: 4294968748) | Selesai (kode) | Hero 230 + kartu; Google ditambahkan; T&C ditunda |
| `32-lupa-password.md` (32 - Lupa Password) | `LAURUM · Lupa Password` (4294968977), `Verifikasi OTP` (4294969044), `Password Baru` (4294969106) | Ketiga frame selesai 26-27 Nov 2026 | Hero 240 + kartu; panduan 3 langkah, kotak kode 6 digit, aturan statis; meter kekuatan dan baris Chat admin tidak dibuat; lihat spec 32 |
| `33-kelola-akun.md` (33 - Kelola akun) | `LAURUM · Kelola Akun` (ID: 4294968821) | Desain 17 Nov 2026 diterapkan di kode; golden diperbarui | Kartu identitas + pil Google, seksi PROFIL/KEAMANAN, Keluar outline, kartu ZONA BERBAHAYA; logo Google memakai aset google.svg |

---

### Referensi Frame Terdeteksi di FigCraft (`docs/design/new-design-laurum.figcraft`)
Daftar frame level teratas yang terbaca dari dokumen aktif FigCraft:
- `LAURUM · Beranda` (ID: 281)
- `LAURUM · Antrean` (ID: 408)
- `LAURUM · Detail Usulan AI` (ID: 512)
- `LAURUM · Detail Order` (ID: 612)
- `LAURUM · Buat Transaksi` (ID: 691)
- `LAURUM · Buat Transaksi · Layanan Dipilih` (ID: 752)
- `LAURUM · Pilih Pelanggan` (ID: 821)
- `LAURUM · Pilih Layanan` (ID: 895)
- `LAURUM · Pelanggan Baru` (ID: 1075)
- `LAURUM · Pembayaran` (ID: 1146)
- `LAURUM · Buat Transaksi` (ID: 1247)
- `LAURUM · Buat Transaksi` (ID: 1309)
- `LAURUM · Struk Pembayaran` (ID: 4294967599)
- `LAURUM · Struk COD` (ID: 4294967729)
- `LAURUM · Detail Order COD` (ID: 4294967861)
- `LAURUM · Detail Order COD · Catat Pembayaran` (ID: 4294967961)
- `LAURUM · Lainnya` (ID: 4294968100) — pilihan pengguna/dibaca MCP12 Nov2026;
  spec19,proposal024 disetujui; implementasi Lainnya + menu Laporan ke /laporan,
  check_all hijau 1109 lulus,1skip. Kartu pendapatan Beranda membuka Laporan mingguan.
- `LAURUM · Tambah Layanan` (ID: 4294968237)
- `LAURUM · Daftar Layanan` (ID: 4294969685)
- `LAURUM · Laporan` (ID: 4294968337)
- `LAURUM · Laporan · Pilih Tanggal` (ID: 4294968452)
- `LAURUM · Masuk` (ID: 4294968692)
- `LAURUM · Daftar` (ID: 4294968748)
- `LAURUM · Kelola Akun` (ID: 4294968821)
- `LAURUM · Info Usaha` (ID: 4294968909)
- `LAURUM · Lupa Password` (ID: 4294968977)
- `LAURUM · Verifikasi OTP` (ID: 4294969044)
- `LAURUM · Password Baru` (ID: 4294969106)
- `LAURUM · Printer & Struk` (ID: 4294969167)
- `LAURUM · Cari Printer Bluetooth` (ID: 4294969275)
- `LAURUM · Printer & Struk — Terhubung` (ID: 4294969351)
