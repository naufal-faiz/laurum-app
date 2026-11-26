# 32 - Lupa password

Rute: /lupa-password, dengan tahap Verifikasi kode setelah permintaan diterima.
Rute /password-baru hanya terbuka dari sesi pemulihan yang terverifikasi.
Template: FormScaffold (Lupa Password, Verifikasi kode); AuthScaffold (Password Baru).

## FigCraft

- Lupa Password, frame 4294968977.
- Verifikasi OTP, frame 4294969044.
- Password Baru, frame 4294969106.

## Interaksi

- Email valid membuka tahap verifikasi dengan pesan yang sama untuk email terdaftar
  maupun tidak terdaftar. Kirim ulang dibatasi 60 detik dan bertahan lintas navigasi.
- Kode enam digit dimasukkan dalam satu AppTextField agar kode dapat ditempel sekaligus.
  FormScaffold menahan tombol Verifikasi di atas keyboard.
- Supabase memverifikasi kode bertipe recovery. Kode salah atau kedaluwarsa
  mempertahankan form dan menawarkan kirim ulang. Kode tidak muncul di state UI
  atau log. Sesi pemulihan tetap menuju form password baru setelah restart.
- Password baru minimal delapan karakter. Kembali dari form membatalkan sesi.
- Pendaftaran tetap memakai tautan konfirmasi. Tautan recovery yang sudah diterbitkan
  tetap dapat membuka form password baru.

## Konfigurasi

Template lokal memakai `supabase/templates/recovery.html`. Template recovery cloud
mengirim kode melalui SMTP dengan tampilan email Laurum yang sudah ada.
Supabase lokal dan cloud mengirim enam digit. Aplikasi juga menerima kode delapan
digit yang terbit sebelum perubahan. Durasi mengikuti konfigurasi Auth Supabase. Acuan FigCraft 10 menit tidak
ditampilkan karena expiry lokal saat ini juga dipakai alur email lain.

## Paritas redesign — Password Baru (frame 4294969106)

| Butir | Jenis | Sumber | Status |
|---|---|---|---|
| busy/visible/errors/error/done | data | authFormProvider(AuthFormKind.recovery) | ada |
| Password | aksi | controller.secret(AuthSecret.password) | ada |
| Konfirmasi password | aksi | controller.secret(AuthSecret.confirmation) | ada |
| Tampilkan/sembunyikan password | aksi | controller.toggleVisible | ada |
| Simpan password | aksi | controller.submit | ada |
| Lanjut setelah sukses | aksi | context.go('/beranda') | ada |
| Kembali / Masuk | aksi | signOut lalu context.go('/masuk') | ada |
| Sukses | keadaan | BannerMessage 'Password berhasil diperbarui' | ada |
| Error | keadaan | BannerMessage error | ada |
| Busy | keadaan | field nonaktif, tombol busy, kembali disembunyikan | ada |
| Field 'Password', 'Konfirmasi password' | key | tes widget | ada |
| Keyboard 300 dp | key | tes keyboard | ada |

### Selisih desain
- Meter kekuatan (3 segmen + 'Kuat') tidak dibuat: tidak ada state kekuatan dan
  password tidak pernah masuk state UI.
- Tiga aturan ditampilkan sebagai panduan statis; hanya minimal 8 karakter yang
  ditegakkan validasi.
- Kartu aturan memakai AppCard outlined (border) karena belum ada varian
  radius 16 + shadow.
- Label Figma 'Password' menggantikan 'Password baru'; tautan 'Sudah selesai?
  Masuk' menggantikan tombol kembali di footer.
- Ilustrasi hero 100 ditempatkan lewat Transform pada slot AuthHero yang ada
  (tanpa mengubah API AuthHero); posisi desain 40/100.

## Audit penyelesaian UI - prompt 100
Rute terkait diperiksa pada 320 px dan skala teks 1,3; sheet input tetap melalui tes keyboard 300 dp.
State relevan dan selisih terakhir terhadap .pen dirangkum pada [audit akhir UI](../../progress/fase-ui.md).
APK Android menjalani smoke perangkat; ini tidak menyatakan semua alur layar diuji manual. iOS dan integrasi produksi belum diuji.
