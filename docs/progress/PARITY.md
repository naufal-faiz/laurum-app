# Paritas Aksi: UI Baru dan Backend

## Koreksi B7d (20 Nov 2026)

Tambahan berat disetujui: satu kolom gram opsional server/Drift, draf berat yang sama
diisi dari penyebutan eksplisit pelanggan. Empty state dan validasi minimum tetap;
koreksi pemilik dipertahankan. Sumber: docs/plans/B7d-berat-usulan.md dan spec 25.

Addendum percakapan disetujui dan diimplementasikan lokal. Sumber: keputusan
pengguna dan docs/plans/B7d-percakapan.md; kontrak di plan B7 utama.
20 Nov: pengguna mengizinkan merge newdesign 7dd054f ke ai-whatsapp untuk uji
tarik-refresh. Callback refresh membaca ulang antreanDataProvider, termasuk
ProposalRepository; B7d tidak diganti. check_all 1394 lulus/4 skip; empat integrasi
Supabase lokal lulus. Android debug lokal 1.0.3+4 menampilkan satu usulan Ani;
konfirmasi gestur oleh pengguna masih menunggu. Tanpa perubahan cloud.
Usulan Menunggu diperbarui lewat sinkron B7c; penarikan AI memakai status
ditutup_otomatis sehingga hilang dari daftar aktif dan masuk riwayat yang sudah ada.
Penerimaan offline tetap lewat TransactionRunner dan order UUID turunan usulan;
server menerima keputusan dengan order valid tanpa membatalkan order/uang.
Tidak mengubah tampilan, golden, atau perilaku pembatalan order legacy.

| Layar | Aksi | Lama/baru | Sumber logika | Tujuan dan sumbernya | Keputusan |
| --- | --- | --- | --- | --- | --- |
| Detail usulan AI | Pembatalan tanpa order terkait | ada keduanya | proposal_review_flow, ProposalActions, acceptProposal | spec 25; keputusan pengguna 20 Nov 2026 | Usulan tetap Menunggu; banner yang ada menjelaskan penahanan, tanpa konfirmasi atau perubahan uang. Pembatalan valid tetap lewat alur lama. |

## Revisi visual dan gambar WhatsApp 13 Nov 2026
- WhatsApp Struk memakai ReceiptDocument yang sama dengan preview untuk PNG lengkap
  2x (320/384 dp). Data, pesan/penerima, PDF, cetak dan guard COD tetap; sumber:
  arahan pengguna dan spec 08. Bukti: receipt_png_preview_test, whatsapp_share_test.
- IconTile mendukung PNG logo Laurum untuk Beranda/BrandLockup. OrderCard menaruh
  harga di footer kanan bawah; callback dan nilai uang tetap (proposal 026).
- Footer detail: latar tombol Edit/Hapus; font global maksimum 100% sesuai HP acuan.
  Tes host antrean mengharapkan batas font 100%, dengan assertion keyboard/viewport
  tetap; tes perilaku lain dipertahankan. Golden hanya komponen/layar terdampak.

Aturan: AGENTS.md, Mode Backend (BE-2 sampai BE-6). Agent mengisi fakta dan menerapkan
aturan BE-4/BE-5; kasus BE-7 menunggu keputusan pengguna.

## Perbaikan login pertama
Perbaikan fatal sinkron dua HP satu akun (permintaan pengguna 13 Nov 2026):
- Root storage recovery kini membuka ulang koneksi, menyediakan Keluar akun yang
  mempertahankan data; disposal menunggu SQL/sync yang berjalan.
- AccountStore.start mencoba fetch Supabase sebelum pemeriksaan setup. Pull berhasil
  setelah kegagalan awal menyelesaikan metadata setup tanpa login ulang.
- DriftSyncRemoteApplier mengirim notifikasi query setelah commit (sebelumnya daftar
  kontak/antrean tetap nol meski data sudah ada di pemilih pelanggan transaksi).
- RecordSyncState mengenali conflict yang sudah valid di SQLite/outbox; penolakan
  server tidak membuat pemetaan profil/pelanggan/antrean gagal saat membuka akun.
- Profil/struk multi-ID legacy dibaca deterministik tanpa menghapus data. Manual sync
  menunggu pekerjaan aktif; push gagal tetap mencoba pull, outbox tetap dipertahankan.
- Tes Supabase lokal nyata: dua sesi/satu akun bertukar pelanggan dan antrean,
  dua transaksi, profil ganda, serta tes RLS/isolasi dua akun yang sudah ada.
- Sumber: PRD B §4/§7, spec 22/30, laporan dan klarifikasi pengguna.
- Bukti: check_all SEMUA HIJAU, 1207 lulus tanpa skip. Kedua tes Supabase lokal
  dijalankan: lintas perangkat (termasuk dua transaksi/profil ganda) dan isolasi akun.

Perbaikan login pertama (izin alur normal pengguna 13 Nov 2026):
- Gate aplikasi dan binding sync menunggu storage akun selesai tanpa error;
  nilai lama/null dari sebelum login tidak membuka form info usaha terlalu cepat.
- Kegagalan pembukaan storage memakai retry lokal dengan sesi tetap aktif.
  Konfirmasi keluar saat pengguna sengaja meninggalkan setup tetap sesuai spec 22.
- Verifikasi: login_storage_readiness (dua skenario) dan check_all hijau,
  1193 lulus/1 skip. APK 1.0.1 belum dibangun ulang dengan fix ini.

## Revisi UX printer, struk dan kontak
Revisi pengguna 13 Nov 2026 (alur normal disetujui):
- Daftar pelanggan: ikon WhatsApp membuka chat nomor terkait, menggantikan `tel:`.
- Struk: refresh memakai PrinterReconnect, loader dan alert hasil; tidak memanggil
  cetak atau penyelesaian order. Cetak dan guard COD tetap melalui jalur semula.
- Printer: modal tampil sebelum discover selesai; savedPrinter membaca preferensi
  perangkat `printer_id`/`printer_name` yang sudah ada, tanpa tabel/cloud baru.
  Discover/connect/restore memakai guard busy yang sama, kontrol modal ikut nonaktif.
- Bluetooth mati: peringatan aktifkan terlebih dahulu, tanpa modal/tombol aktivasi.
- Alert struk/printer: success hijau, warning jingga, error merah, info biru; ikon/teks
  tetap menjelaskan state. Sumber: arahan pengguna; spec 06, 08, 12.
- Verifikasi: check_all hijau, 1191 lulus/1 skip. r4_finish_flow mempertahankan
  asersi ledger/status; retry cetak melalui Cetak, Refresh terbukti tidak mencetak.

## Audit awal (jalankan sekali di branch backend-newdesign)
Daftar perubahan newdesign di zona logika dibanding dev2backend:

    git diff --stat dev2backend..newdesign -- lib/features/*/state lib/features/*/data \
      lib/core/persistence lib/core/sync supabase tool lib/app.dart lib/main.dart \
      lib/main_dummy.dart pubspec.yaml

Setiap file di daftar itu: tentukan apakah memuat perilaku baru (aksi, state, data), lalu
catat sebagai baris di tabel.

## Tabel
Diverifikasi 12 Nov 2026 di branch backend-newdesign terhadap kode, spec layar, PRD A/B,
dan proposal. Kelima baris titik awal sudah diganti fakta; baris 6-10 adalah perilaku baru
dari daftar diff di atas. Tidak ada kasus BE-7 pada daftar ini.

| Layar | Aksi | Lama | Baru | Sumber logika | Tujuan dan sumbernya | Keputusan | Status |
|---|---|---|---|---|---|---|---|
| Navigasi | Laporan | ada di nav bawah (`app_router.dart` dev2backend:93) | ada, di luar nav bawah; dibuka dari kartu Beranda dan menu Lainnya (`settings_operational_section`) | `reportViewProvider` | PRD A Laporan ringkasan; proposal 012 (slot nav dikorbankan sementara) | BE-4a: tetap terjangkau dari dua tempat | terverifikasi |
| Antrean | Cari | tidak ada (`git grep Cari dev2backend -- lib/features/orders/pages` kosong) | ada; menyaring nama/nota/ringkasan/nota usulan | `features/orders/state/antrean_search.dart` di atas `antreanDataProvider` | spec 01-antrean-beranda:42 | BE-5a: data dari repository yang sudah ada | terverifikasi |
| Beranda | Ringkasan (layar) | tidak ada (`lib/features/beranda` tidak ada di dev2backend) | ada | `beranda_view.dart`, `beranda_services.dart` dari `antreanDataProvider`, `customerDirectoryProvider`, `weeklyReportViewProvider`, `businessProfileProvider` | spec 01-beranda:11-16,51-53 | BE-5a: semua angka dari provider nyata, tanpa provider baru | terverifikasi |
| Beranda | Omzet minggu berjalan terpisah dari periode Laporan | tidak ada | ada | `weeklyReportViewProvider` (`report_view.dart`, periode 1) | spec 01-beranda:16,71-76; izin pengguna 12 Nov 2026 | BE-5a | terverifikasi |
| Usulan AI | Nilai akurasi | tidak ada (file baru dibanding dev2backend) | hanya di build dummy; provider produksi `{}` | `proposal_demo_accuracy.dart`, fixture `proposal_demo_accuracy_fixture.dart` di `main_dummy.dart` | fixture contoh visual 10 Nov 2026 | BE-6: build backend merender peta kosong, bukan skor | terverifikasi |
| Usulan AI | Berat draf opsional (min 0,5 kg) dipakai order | tidak ada | ada | `proposal_draft.dart` (`weightMilli`, `weightError`), `proposal_order.dart` (`lineTotal`) | spec 25-detail-usulan-ai:114-118 | BE-5a | terverifikasi |
| Transaksi | Hapus baris ikut membatasi diskon ke subtotal baru | tidak ada (dulu hanya `setDiscount` yang menjaga) | ada | `transaction_draft.dart` `remove()` clamp | spec 02-buat-transaksi:111-113 (izin pengguna) | BE-5a | terverifikasi |
| Nota tersimpan | Unduh PDF dari pratinjau struk | tidak ada | ada | `receipt_document.dart`, `receipt_download.dart` (`FileReceiptDownloadService`) | spec 08-nota-tersimpan:28-29,44 | BE-5a | terverifikasi |
| Aplikasi | Gate loader data lokal | tidak ada (`lib/app.dart` dev2backend hanya menunggu penyimpanan) | ada | `lib/app.dart` menunggu `antreanDataProvider`, `customerDirectoryProvider`, `weeklyReportViewProvider` | spec 01-beranda:76 | BE-5a: provider setara ada di build Drift/backend | terverifikasi |
| Auth | Buat password baru dari tautan pemulihan | tidak ada (layar baru; `change_password_sheet` menuntut password lama) | ada: `/password-baru`, dipaksa router selama sesi recovery | `auth_form.dart` (`AuthFormKind.recovery`) → `auth_session.recoverPassword` → `AuthService.setRecoveredPassword` → gateway `changePassword` | prompt B3b:3-4; PRD B pemulihan password | BE-5a: tujuan ada di PRD, sesi dari tautan recovery | terverifikasi |

| Pelanggan | Impor kontak HP | ada UI, tetapi sumber kontak hanya fixture (`FakeContactSource`) | membaca kontak HP asli lewat `DeviceContactSource` (`flutter_contacts` + izin `READ_CONTACTS`); hanya kontak dicentang yang disimpan | `contactSourceProvider` → `contactImportProvider` dan `contactsProvider` | spec 17-impor-kontak:22-25; PRD B:195; izin pengguna 12 Nov 2026 | BE-5b: sumber data nyata ditambahkan, data hanya dari repository pelanggan | terverifikasi |
| Printer dan struk | Printer tersimpan | `printer_id`/`printer_name` ditulis saat connect, tidak pernah dibaca | disambung ulang otomatis saat halaman Printer dibuka (`printerRestoreProvider`), diam bila printer mati | `LocalSettingsRepository` + `PrintService.connect` | spec 06-printer-struk:22; permintaan pengguna 12 Nov 2026 | BE-5a: tanpa state atau tabel baru | terverifikasi |

## Log tugas backend
- 13 Nov 2026, diagnosis lanjut resume WhatsApp: kedip kembali saat printer terhubung.
  Pada APK lama, software rendering dan TextureView (dibuktikan hierarchy/mapping)
  sama-sama masih berkedip menurut pengguna. Perubahan native eksperimental dibatalkan.
  Pengguna menghapus APK lama dan mengizinkan debug ulang kode terbaru di HP lewat
  koneksi nirkabel. Build debug diizinkan; APK release tidak dibangun ulang.
  Flutter debug terbaru berhasil dipasang/dijalankan. Pengguna menyatakan belum kedip
  setelah dicoba berulang; log mencatat 2 startScan, 1 connect, 0 error Flutter.
  Renderer eksperimental dibatalkan; kode tetap 42e284f. Debugger dilepas, app tetap
  terpasang; perilaku release baru belum diverifikasi karena release belum dibangun.
- 13 Nov 2026, flicker Bluetooth/impor kontak: aksi dan data tersimpan tetap sama.
  DriftChangeMonitor tidak mengirim invalidasi bisnis untuk local_settings/outbox/
  sync_cursors; subscriber sinkronisasi memakai stream sendiri. Kontak HP dibaca
  sekali per sesi impor; perubahan pelanggan hanya memetakan ulang duplikat.
  Printer/daftar impor mempertahankan konten saat reload. Sumber: laporan pengguna,
  spec 06/17; tes device_metadata_refresh/device_work_refresh dan kedua tes visibility.
  Pengguna melarang rebuild APK. Diagnosis ADB nirkabel pada SM-N975F: scan/connect
  berjalan, Skia aktif, pengguna tidak melihat kedip pada percobaan ini di APK lama.
  Layar putih menyeluruh belum berhasil direproduksi; perbaikan refresh teruji otomatis.
  check_all: SEMUA HIJAU (1182 lulus/1 skip), 6 tes regresi baru, tanpa rebuild APK.
- 12 Nov 2026, APK laundry rumah: tidak ada aksi UI yang berubah. Release memakai
  Drift + konfigurasi Supabase publik yang tersedia, DEMO_SEED nonaktif. Izin INTERNET
  tersedia di manifest utama agar login/sinkronisasi berjalan pada release.
  APK ARM64 27,4 MB, non-debug, tanda tangan cocok dengan app-debug untuk pembaruan.
  Verifikasi: check_all SEMUA HIJAU (1172 lulus/1 skip); pemasangan HP menunggu pengguna.
- 12 Nov 2026: izin pengguna membuat hanya Nama pelanggan wajib, serta menyetujui
  url_launcher 6.3.3 dan share_plus 13.3.1 untuk WhatsApp nyata.
  Verifikasi akhir: check_all SEMUA HIJAU (1172 lulus/1 skip), APK debug Android berhasil.
  Lima golden struk diperbarui karena baris No. HP; uji WhatsApp perangkat/iOS menunggu.

| Layar | Aksi | Lama/baru | Hasil | Sumber logika | Tujuan/sumber | Keputusan | Bukti |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Tambah/edit pelanggan | Simpan | ada keduanya | hanya Nama wajib, field lain boleh kosong; tanpa migrasi | AddCustomerForm, CustomerEditController, repository yang sama | arahan pengguna 12 Nov 2026; spec 05/14 | string kosong mempertahankan kontrak data; nomor kosong bukan duplikat | customer_optional_fields_test |
| Struk | WhatsApp | ada keduanya | PNG lengkap + pesan otomatis; nomor kosong memilih penerima; No. HP tampil `-` | ReceiptPrint, receiptDocument, DeviceExternalLauncher | arahan pengguna 12 Nov 2026; spec 08 | Android ACTION_SEND; iOS lembar berbagi, penerima dipilih manual; belum diuji di iOS | whatsapp_share_test, receipt_whatsapp_optional_phone_test |
| Detail pelanggan/order/usulan | WhatsApp | ada keduanya | profil membuka chat; detail order membawa pesan status; usulan membuka chat tanpa pesan; tanpa nomor membuka WhatsApp umum | ExternalLauncher, callback Page | arahan pengguna 12 Nov 2026; spec 09/13/25 | memakai launcher nyata pada build Drift; dummy/tes tetap palsu | customer_profile_section_test, receipt_page_test |

- 12 Nov 2026, B5.3 + B5.4: chip 80 mm menampilkan pesan coming soon; impor kontak
  memakai `DeviceContactSource` pada build Drift; printer tersimpan disambung ulang
  otomatis. Dua baris tabel di atas ditambahkan.
- 12 Nov 2026, B3b irisan state/data: sesi Auth disegarkan dari deep link
  `laurum://auth-callback` dan "Lanjut" pada Cek email memeriksa sesi server. Tidak ada
  aksi UI baru yang dihapus/ditambah, jadi tabel tidak berubah.
- 12 Nov 2026, B3b irisan UI: layar "Buat password baru" (`/password-baru`) mengakhiri
  sesi recovery tanpa menanyakan password lama. Baris tabel di bawah ditambahkan.

## Tarik-refresh lintas perangkat (033, 16 Nov 2026)

| Layar | Aksi | Dasar | Sumber logika dan tujuan | Keputusan | Verifikasi |
| --- | --- | --- | --- | --- | --- |
| Semua layar data hidup | Tarik-refresh | Proposal033, disetujui pengguna | SyncService.syncNow: push lalu pull, muat query baca-saja; DataRefreshActions dan AppDataRefresh melalui Root/Sub/FormScaffold | Tanpa reset akun/draft/filter; pesan offline/gagal/belum siap; respons akun lama tidak membaca akun baru | data_refresh_actions_test, data_refresh_pages_test, data_refresh_two_devices_test, app_data_refresh_test |

## Penautan WhatsApp nyata (B7f, 23 Nov 2026)

| Layar | Aksi | Lama/baru | Sumber logika | Tujuan dan sumbernya | Keputusan | Bukti |
| --- | --- | --- | --- | --- | --- | --- |
| Pengaturan AI & WhatsApp | Status terhubung | ada keduanya | whatsappConnectionProvider -> wa-status | PRD B 12; spec 28 | FakeWhatsappConnection diganti gateway nyata; build dummy tetap palsu | ai_settings_pages_test, ai_settings_state_test |
| Hubungkan WhatsApp | Pindai QR | ada | whatsappLinkProvider -> wa-connect tanpa nomor | PRD B 12; spec 28 | QR Evolution ditampilkan Image.memory; kedaluwarsa 60 dtk; polling wa-status 3 dtk | ai_sections_test, whatsapp_link_keyboard_test, golden whatsapp_waiting |
| Hubungkan WhatsApp | Kode pasangan | baru (disetujui pengguna) | whatsappLinkProvider -> wa-connect dengan number | PRD B 12; keputusan pengguna 21 Nov 2026 | SegmentedControl QR \| Nomor telepon memakai komponen registry; 0 depan -> 62 di server | ai_settings_state_test, ai_settings_pages_test |
| Pengaturan AI & WhatsApp | Putuskan koneksi | ada | whatsappConnectionProvider.disconnect -> wa-disconnect | PRD B 12; spec 28 | logout instance Evolution lalu stempel terputus; gagal = status tidak berubah | wa-disconnect handler.test, ai_settings_pages_test |

Akurasi AI contoh tetap tidak dirender sebagai data nyata pada build Drift (AI-7);
proposalSeedProvider hanya diisi fixture pada build dummy.
