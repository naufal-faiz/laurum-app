# 32 - Lupa password

Rute: /lupa-password, dengan tahap Verifikasi kode setelah permintaan diterima.
Rute /password-baru hanya terbuka dari sesi pemulihan yang terverifikasi.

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
