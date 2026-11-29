# Keamanan dan pembukaan beta Laurum

Mulai dengan beta undangan dalam gelombang 20–25 pengguna. Buka pendaftaran
lebih luas setelah kontrol staging lulus dan satu gelombang beta berjalan
selama tujuh hari tanpa insiden akses data, autentikasi, atau anggaran email.

## Kontrol Auth

| Jalur | Konfigurasi awal staging | Bukti lulus |
|---|---|---|
| Login email dan sandi | Baca pengaturan Auth aktif. Ukur throttling pada password grant secara terpisah. Tambahkan CAPTCHA server pada login, daftar, dan reset. | Akun fixture dibatasi saat melewati batas, UI menangani 429, login pulih setelah jeda. Periksa juga dua akun di satu IP agar jaringan bersama tetap bisa dipakai. |
| Daftar dan reset | Jeda kirim ulang 60 detik. Konfirmasi pendaftaran lewat tautan, reset lewat OTP enam digit. Masa berlaku awal 15 menit untuk email Auth di staging. | Mailpit mencatat satu email saat permintaan diulang dalam jeda. Email sah berikutnya berhasil setelah jeda. Uji kode salah, kedaluwarsa, dipakai ulang, sandi lama ditolak, dan login dengan sandi baru. |
| Antiotomasi | Integrasikan challenge dan token CAPTCHA pada klien Flutter serta verifikasi Supabase di staging sebelum mengaktifkan persyaratannya. | Permintaan langsung tanpa token gagal. Klien beta lulus pada login, daftar, reset, dan OAuth Google. Uji challenge gagal dan token kedaluwarsa. |

Jangan menganggap `sign_in_sign_ups` membatasi password grant hanya karena
namanya. Cocokkan endpoint dan versi Auth dengan dokumentasi resmi dan
verifikasi pada staging. Jika batas efektif belum memadai, tentukan kontrol
di lapisan yang juga berlaku pada panggilan langsung ke Auth. Jeda di Flutter
untuk umpan balik pengguna. Hindari penguncian akun permanen akibat percobaan gagal.

## Anggaran email

- Proposal awal staging dan beta tertutup: batas Supabase **30 email Auth/jam**
  untuk seluruh proyek dengan SMTP khusus atau Send Email Auth Hook. Pisahkan
  kredensial staging dari produksi. Gunakan Mailpit untuk regresi rutin.
- Tetapkan batas total pada penyedia yang benar-benar menolak pengiriman saat
  kuota habis atau gunakan Send Email Hook dengan pencatatan kuota atomik.
  Angka simulasi **100 email/hari dan 2.000 email/bulan**. Sebelum mengaktifkan
  produksi, sesuaikan dengan kuota paket, biaya per email, dan volume normal.
  Anggaran efektif adalah batas terendah di antara semua lapisan.
- Alert di 50%, 80%, dan 95% kuota. Sisakan kapasitas untuk reset dan pemulihan.
  Jika kuota total tidak bisa dibagi per jenis email, hentikan gelombang
  pendaftaran sebelum kuota habis agar reset tetap tersedia.
- Uji di staging bahwa permintaan paralel, retry, kegagalan SMTP, dan perubahan
  hari tidak melewati batas. Pastikan kegagalan penyedia tidak dicatat sebagai
  email berhasil dan tidak disertai retry otomatis tanpa batas.
- Pantau volume per jenis email, penolakan, bounce dan keluhan spam. Log cukup
  memuat waktu, jenis, status, dan ID korelasi. Hindari OTP, token, sandi,
  dan isi email. Pakai domain pengirim dengan SPF, DKIM, serta DMARC.

Referensi: [Supabase Auth rate limits](https://supabase.com/docs/guides/auth/rate-limits),
[CAPTCHA](https://supabase.com/docs/guides/auth/auth-captcha),
[SMTP](https://supabase.com/docs/guides/auth/auth-smtp),
dan [Send Email Auth Hook](https://supabase.com/docs/guides/auth/auth-hooks/send-email-hook).

## Kriteria lulus sebelum membuka beta

1. Kandidat APK lulus tes autentikasi dan smoke di HP. Build yang diedarkan
   sudah kompatibel sebelum pengaturan CAPTCHA diwajibkan di server.
2. Verifikasi isolasi data dua usaha pada staging dengan fitur produksi aktif,
   termasuk pesanan, pelanggan, penyimpanan, RPC, dan usulan WhatsApp. Tinjau
   RLS dan Security Advisor. Pastikan tidak ada kunci privat di APK atau log.
3. Uji webhook dengan akun uji. Header sah diterima, header kosong atau salah
   ditolak, dan replay tidak menggandakan usulan. Pertahankan akses admin n8n
   dan Evolution di jaringan privat. Tinjau ulang advisori Docker, terutama
   Baileys. Tahan fitur WhatsApp dari beta jika risiko kritisnya belum ditutup.
4. Uji pembatasan Auth dan email di staging, simulasi ambang kuota dan alert,
   serta uji pemulihan cadangan data. Pastikan kredensial admin memakai MFA.
5. Catat persetujuan rilis, versi APK, tanggal dan bukti tiap tes, serta penanggung
   jawab pemantauan. Saat ada insiden, hentikan undangan, batasi jalur yang kena
   dampak, rotasi kredensial yang terpapar, dan verifikasi login/reset setelah
   pemulihan. Perluas cohort bertahap setelah evaluasi.

Status lokal: Auth menjalankan jeda 60 detik, masa berlaku 15 menit, dan OTP
enam digit. Pendaftaran fixture menerima HTTP 200 dan kirim ulang langsung
menerima HTTP 429. Regresi Auth lulus 32 tes. Saat memakai penampung email
bawaan, CLI lokal mengganti kuota email efektif menjadi 360.000/jam. Bukti
429 ini memverifikasi jeda kirim ulang, sedangkan kuota total harus diuji
di staging dengan konfigurasi pengiriman yang akan dipakai.

Ambang produksi, CAPTCHA, batas harian/bulanan, dan hasil uji staging masih
menjadi prasyarat pembukaan beta. Migrasi aditif `20261127120000_auth_email_quota.sql`
menyediakan `reserve_auth_email()` untuk caller server. Fungsi ini mencatat
reservasi atomik pada batas 30/jam, 100/hari, dan 2.000/bulan menurut UTC.
Hook harus memperoleh reservasi sebelum mencoba pengiriman dan menghentikan
pengiriman jika fungsi menolak atau tidak dapat dihubungi. Kegagalan penyedia
tetap memakai reservasi untuk mengantisipasi timeout setelah email diterima.
Regresi pgTAP lokal lulus 414 tes. Enam reservasi paralel untuk satu slot
tersisa menghasilkan satu persetujuan dan lima penolakan.

## Staging lokal

`supabase/scripts/start-auth-staging.ps1` menyiapkan proyek `laurum-staging` di
folder sementara dengan database terpisah di port 55322, Auth di 55321, dan
Mailpit di 55324. Jalankan dari jaringan pengembangan privat. Skrip menjalankan
hook di port 55328 selama terminal aktif. Hook menolak permintaan tanpa tanda
tangan, hanya menerima alamat fixture `@example.test`, dan selalu memesan
kuota sebelum mengirim ke Mailpit.

Jalankan `supabase/scripts/test-auth-staging.mjs` dengan
`LAURUM_STAGING_PUBLIC_KEY` dan `LAURUM_STAGING_SERVICE_KEY` dari status CLI untuk
workdir staging. Set `LAURUM_STAGING_TEST_LOGIN_LIMIT=1` untuk uji bucket login
terisolasi. Konfigurasi staging memakai isi ulang 15 per 5 menit pada bucket
token dan verifikasi. Burst token bisa mencapai 30.

Hasil akun fixture: pendaftaran dan login tanpa CAPTCHA ditolak, konfirmasi
pendaftaran dan reset OTP berhasil, kirim ulang langsung ditolak, OTP bekas
ditolak, dan sandi baru bisa dipakai. Ketiga batas kuota menghasilkan HTTP
429 tanpa email baru di Mailpit. Hook tanpa tanda tangan menghasilkan HTTP
401. Setelah GoTrue memakai IP dari Kong, login menghasilkan 429 saat bucket
habis dan kembali berhasil setelah isi ulang. Port GoTrue tidak dipublikasikan.

Turnstile lokal memakai kunci uji Cloudflare. Pengujian HTTP ini belum
memverifikasi tantangan interaktif Flutter, domain staging HTTPS, maupun
pengiriman penyedia eksternal. Semua itu tetap menjadi prasyarat beta.

### Kandidat uji Flutter dan Gmail

- Sajikan hanya aset `supabase/staging/turnstile` melalui HTTPS dan set
  `AUTH_TURNSTILE_URL` ke URL halaman dengan parameter `sitekey` publik.
  Gateway mengambil token baru untuk setiap login, pendaftaran, dan reset.
  Pembatalan challenge tidak mengirim permintaan Auth.
- Untuk Android, build debug dengan `LAURUM_STAGING_APK=1` dan
  `AUTH_CALLBACK_SCHEME=laurum-staging`. Paket
  `com.cashier.laurum.staging` memiliki penyimpanan terpisah. Untuk uji lokal
  gunakan ADB reverse pada port 55321 dan endpoint loopback staging. Akses
  HTTPS sementara hanya untuk aset Turnstile, bukan API lokal.
- Gmail dapat dipakai untuk uji eksternal dengan App Password. Isi file lokal
  `.env.staging.smtp` dengan `LAURUM_STAGING_GMAIL_USER`,
  `LAURUM_STAGING_GMAIL_APP_PASSWORD`, dan `LAURUM_STAGING_EMAIL_RECIPIENT`.
  Tautan konfirmasi eksternal juga memerlukan `LAURUM_STAGING_PUBLIC_API`
  yang menunjuk ke API staging HTTPS. Jalur Gmail membatasi penerima ke satu
  alamat uji dan memakai kuota yang sama dengan jalur Mailpit.
- Regresi staging lulus 414 tes database. Backup penuh PostgreSQL dipulihkan
  ke database sementara. Riwayat sembilan migrasi, satu baris meter email,
  18 tabel RLS, dan hak eksekusi fungsi kuota cocok dengan sumber.
  `test-storage-staging.mjs` juga lulus: objek fixture JPEG diekspor dan
  dipulihkan dengan SHA-256 identik. Akun usaha lain dan anon tetap ditolak.
- APK Laurum Staging terpasang terpisah di SM-N975F. Login fixture melalui
  WebView Turnstile HTTPS, onboarding, Beranda, dan Antrean lulus smoke test.
  Pelanggan, layanan, dan transaksi COD A-0001 dibuat di SM, tampil di Nota
  dan Antrean, lalu terverifikasi di database staging. Backup ulang memulihkan
  ketiga baris fixture serta pengaturan RLS ke database sementara.
  Reset sandi di SM lulus melalui Mailpit. OTP membuka Password Baru,
  penyimpanan kembali ke layar Masuk, dan sandi baru berhasil dipakai.
  Pengujian ini menggunakan kunci Turnstile uji dan API lokal melalui ADB.
  Suite Flutter lulus 1.432 tes. Empat tes integrasi yang dilewati suite utama
  lulus saat dijalankan terpisah dengan Supabase lokal. Setelah Docker
  dimulai ulang, smoke Auth, kuota email, dan pemulihan objek Storage lulus
  lagi di staging. Gmail eksternal dan Auth HTTPS bersama masih menunggu
  konfigurasi staging yang sesuai.

### Syarat uji rilis

1. Gunakan endpoint Auth staging HTTPS yang terpisah dari produksi dan
   memiliki kredensial staging sendiri. Jangan publikasikan stack CLI lokal
   yang memakai kunci bawaan.
2. Aktifkan Turnstile dengan sitekey dan secret staging pada domain yang
   diizinkan. Uji login, daftar, dan reset pada APK kandidat.
3. Isi konfigurasi Gmail staging dan verifikasi email masuk ke satu kotak
   surat uji. Buka tautan pendaftaran di SM dan selesaikan reset OTP lewat
   pengiriman eksternal. Pastikan kuota menghentikan pengiriman dan alert
   anggaran dapat diterima.
4. Ulangi pemeriksaan isolasi dan pemulihan pada konfigurasi yang akan
   dipakai peserta. Pakai artefak Android yang ditandatangani untuk
   distribusi beta. Tahan fitur WhatsApp jika temuan kritis belum ditutup.

### APK release untuk uji privat

- `start-staging-https.ps1` menyediakan HTTPS di `127.0.0.1:55331`.
  API hanya dapat dicapai lewat loopback dan ADB reverse. CA lokal hanya
  dipercaya oleh klien Supabase pada APK staging beta. APK reguler memakai
  konfigurasi TLS yang biasa.
- `build-staging-release.ps1 -TurnstileUrl <url>` membuat APK arm64 bertanda
  tangan untuk paket `com.cashier.laurum.staging.beta`. Kunci dan password
  terenkripsi DPAPI disimpan di `%LOCALAPPDATA%/Laurum/StagingSigning`.
  Paket debug staging dan aplikasi utama dapat tetap terpasang.
- Domain staging publik, widget Turnstile dengan kunci non-uji, dan Gmail
  eksternal tetap memerlukan konfigurasi terpisah sebelum distribusi beta.
- APK release 1.1.1+9 lolos verifikasi signature v2 dengan sertifikat
  Laurum Staging. APK terpasang di SM-N975F dan login fixture dengan
  Turnstile uji melalui HTTPS privat berhasil. Order A-0001 dari perangkat
  uji sebelumnya tampil di Antrean APK release. Klien tanpa CA staging
  ditolak, dan proxy mengembalikan 404 pada rute admin Auth.

### Uji Auth cloud di SM-N975F

- Akun percobaan menerima email konfirmasi di Gmail. Tautan membuka Laurum
  reguler 1.1.1+9 dan membawa pengguna ke Pengaturan Usaha.
- Alur Lupa password membuka layar verifikasi dan mengirim OTP enam digit
  ke email akun percobaan. Setelah menyimpan sandi baru, pengguna kembali
  ke layar Masuk dan berhasil masuk dengan sandi baru.
- Bukti ini berlaku untuk proyek cloud dan paket reguler yang diuji.
  Kandidat beta masih memerlukan uji Turnstile dengan kunci asli, kuota
  pengiriman beserta alert anggaran, serta isolasi dan pemulihan backup
  pada konfigurasi yang akan dipakai peserta.

### Validasi staging dengan Turnstile asli

- APK staging beta bertanda tangan v2 terpasang di SM-N975F. Pendaftaran
  berhasil melewati Turnstile asli dan menampilkan instruksi konfirmasi.
  Mailpit menerima email fixture dan tautannya mengonfirmasi akun di Auth
  staging. Permintaan login tanpa token ditolak oleh Auth dengan CAPTCHA.
- Suite database lulus 414 tes. Backup PostgreSQL dipulihkan ke database
  sementara dengan role pemulihan lokal. Sembilan migrasi, akun fixture,
  19 tabel dengan RLS, dan hak eksekusi RPC kuota terverifikasi.
- Dua akun fixture menguji isolasi Storage pada staging. Objek dipulihkan
  dengan SHA-256 identik dan akses usaha lain serta anon ditolak.
- Login akun fixture dengan Turnstile asli membuka Pengaturan Usaha di SM.
  Permintaan reset membuka verifikasi dan Mailpit menerima OTP enam digit.
  OTP diterima, penyimpanan sandi baru mengembalikan pengguna ke layar Masuk,
  dan login dengan sandi baru berhasil.
- Hook email staging memberikan keputusan 429 pada batas 30/jam, 100/hari,
  dan 2.000/bulan. Mailpit tidak menerima email fixture yang ditolak.
- Pemantau anggaran staging berjalan bersama hook email dan memeriksa meter
  setiap 30 detik. Simulasi 50%, 80%, dan 95% untuk jam, hari, dan bulan
  menghasilkan peringatan ke `budget-alerts@example.test` di Mailpit.
  Uji ulang dengan state yang sama tidak menggandakan pesan. Periode baru
  bisa memicu peringatan lagi.
- Peringatan 80% simulasi (`ad9c08f3`) diterima di Gmail uji.
  Jalankan staging dengan `-UseGmailBudgetAlerts` untuk mengirim peringatan
  otomatis ke penerima uji yang sudah dikonfigurasi. State Gmail terpisah
  dari state Mailpit. Dalam simulasi 95 reservasi harian, SMTP Gmail
  menerima peringatan otomatis 50%, 80%, dan 95%. Meter dan state staging
  dipulihkan sesudah simulasi. Pengguna mengonfirmasi ketiga email masuk
  ke Gmail uji.

### Persiapan kandidat beta

- APK staging 1.1.1+9 memakai `AUTH_TURNSTILE_URL` dengan hostname Workers
  tetap dan Auth staging. APK reguler yang sekarang terpasang memakai Auth
  cloud dan tidak meminta challenge Turnstile. Pengguna menyatakan uji Auth
  di SM dan pemulihan WhatsApp cukup untuk melanjutkan persiapan.
- Target kandidat adalah `laurumdb` di organisasi Laurum One. Pengguna
  mengotorisasi penghapusan data uji dan akun Auth tanpa backup. Reset
  terverifikasi: akun, sesi, usaha, pesanan, penautan, dan objek Storage nol.
  Skema dan konfigurasi aplikasi dipertahankan. Migrasi kuota sudah
  diterapkan, dan izin reservasi hanya tersedia untuk role server.
- Siapkan migrasi, HTTPS hook kuota, SMTP, alert operator, dan callback
  untuk paket kandidat. Build bertanda tangan harus memakai URL Turnstile
  tetap dan endpoint cloud beta serta dapat dipasang berdampingan dengan
  aplikasi reguler. Aktifkan kewajiban CAPTCHA hanya pada proyek beta.
- Kandidat `-UseLaurumCloud` telah dibangun dengan URL Turnstile tetap,
  endpoint Laurum One dan kunci publik. Tanda tangan APK v2 lolos dan
  kandidat terpasang di SM-N975F. Callback reguler dan kandidat sudah
  diizinkan. Auth cloud mewajibkan Turnstile dan menolak login tanpa token.
- Batas email Auth bawaan adalah 30/jam. Send Email Hook cloud memakai
  Edge Function `auth-email-beta` dan Gmail uji. Uji endpoint cloud
  memverifikasi tanda tangan dan penolakan pada batas 30/jam, 100/hari,
  dan 2.000/bulan sebelum SMTP; baris simulasi sudah dihapus. Pengguna
  mengonfirmasi tautan Gmail membuka APK kandidat, OTP enam digit diterima,
  dan login dengan sandi baru berhasil di SM. Meter cloud mencatat
  reservasi dari pengujian.
- Uji fixture di Laurum One membuktikan isolasi usaha, pelanggan, dan
  pesanan antara dua pemilik serta menolak perubahan pesanan antar-pemilik.
  Fixture database di-rollback. Uji Storage cloud memulihkan objek yang
  identik dan menolak pembacaan oleh pemilik lain maupun anon.
- Ekspor cloud dipulihkan ke PostgreSQL lokal sementara dengan publication
  `supabase_realtime` disiapkan. Jumlah baris 26 tabel, hash sandi Auth,
  dan pembatasan akses RPC kuota diverifikasi. Sesi Auth tidak dibawa.
- Pengguna mengonfirmasi satu transaksi uji muncul di Antrean dan Nota
  di APK kandidat pada SM.
- Pemantau terpasang pada hook Auth Laurum One. SMTP Gmail mengakui tiga
  peringatan 50%, 80%, dan 95% dari simulasi meter harian cloud. Ulang
  panggilan tidak mengambil ulang klaim sukses. Meter dan catatan simulasi
  dibersihkan. Pengguna mengonfirmasi ketiganya masuk ke Gmail uji.
- Gelombang pertama memakai APK privat 1.1.1+10 (Android ARM64) yang pengguna
  bagikan langsung kepada penguji pilihan. WhatsApp bergantung pada
  komputer pengembangan, Docker, dan tunnel yang aktif.
- APK final 1.1.1+10 memakai label Laurum, paket reguler, callback
  `laurum://auth-callback`, Turnstile tetap, dan Google Web Client ID Laurum
  One. Tanda tangan cocok dengan Laurum reguler yang terpasang, dan upgrade
  di SM berhasil. Uji Auth terarah lulus 20 tes. Pengguna mengonfirmasi
  Google Sign-In dan pendaftaran manual dengan Turnstile berhasil di SM.
  Build privat ini memakai
  keystore debug Laurum yang fingerprint Android-nya sudah terdaftar.
- Setelah uji, akun, sesi, data usaha, dan meter uji Laurum One dibersihkan
  kembali. Turnstile, Google, callback, kuota, dan hook email terverifikasi
  tetap aktif. APK distribusi memiliki hash yang sama dengan APK uji SM.
- Ulangi alur utama di APK kandidat, kuota dan alert, isolasi dua usaha,
  serta pemulihan database dan Storage pada target cloud beta. Jika WhatsApp
  disertakan, jelaskan bahwa layanan bergantung pada komputer dan tunnel
  pengembangan yang aktif. Tunggu persetujuan sebelum membuka undangan.
