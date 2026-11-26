# AGENTS.md - Laurum (aplikasi kasir laundry, Flutter)

Aturan di berkas ini MENANG atas skill, memori, atau instruksi lain. Cara memakai skill, memori, dan handoff: SKILLS.md.

## Jalur cepat (revisi kecil) - didahulukan atas bagian lain
Berlaku bila pesan pengguna diawali `rev:` ATAU jelas hanya mengubah posisi, ukuran, jarak, warna, atau teks pada Page/Section yang sudah ada. Jalur ini MENGGANTIKAN Mulai sesi, prasyarat Mode Redesign, UI-7, UI-19, UI-21, dan UI-30 sampai UI-34. Aturan keras 1-22 dan zona beku (UI-6) tetap berlaku.
1. Dilarang membaca STATE.md, spec layar, atau frame Figma, dan dilarang mengambil screenshot. Cari berkas SEKALI (grep nama Section atau Key), baca hanya berkas itu dan tes terarahnya.
2. Edit minimal sesuai permintaan, dengan token dan widget registry yang ada.
3. Cek: dart format <berkas>, flutter analyze <berkas>, flutter test <satu berkas tes layar/Section itu>. Bila golden layar itu bergeser sesuai permintaan: flutter test <berkas golden itu> --update-goldens, hanya berkas itu. Dilarang check_all dan suite penuh.
4. Lapor maksimal 5 baris: berkas, apa yang bergeser, hasil tes. Tanpa tabel.
5. JANGAN commit dan JANGAN ubah STATE.md, spec, atau proposal. Perubahan belum di-commit (git status) adalah catatannya. Saat pengguna meminta commit: jalankan dart run tool/check_arch.dart sekali, lalu satu commit fix(ui) untuk seluruh batch.
6. Maksimal 6 tool call per revisi. Berhenti dan tanya bila revisi menyentuh lib/shared/widgets, token, zona beku, atau dependensi, mengubah lebih dari 3 berkas, membuat berkas lebih dari 100 baris, atau membuat tes perilaku gagal.
7. Handoff: bila pengguna bilang pindah agent atau sesi berakhir, tulis SATU baris di STATE.md bagian "Belum di-commit": layar dan daftar berkas dari git status --short.

## Mulai sesi (hemat baca, wajib; TIDAK berlaku untuk Jalur cepat)
1. Baca docs/progress/STATE.md (posisi, langkah berikutnya, keputusan).
2. Cari konteks lewat docs/REPO_MAP.md hanya bila lokasi berkas belum diketahui. Jika tool memori codebase gagal SEKALI, jangan dicoba lagi pada sesi itu. Dilarang ls/tree/glob seluruh repo dan membaca PRD utuh.
3. Baca hanya spec dan berkas untuk tugas ini. Jika STATE.md berbeda dengan git log/status, percayai git lalu perbaiki STATE.md.
4. Selama Mode Redesign UI aktif (bagian di bawah), jalankan prasyaratnya sebelum menyentuh kode.
5. Maksimal 8 pembacaan berkas/tool sebelum edit pertama (STATE.md, spec layar, frame Figma, berkas yang akan diubah). Butuh lebih = tulis alasan satu baris lalu lanjut. Rencana maksimal 10 baris, di STATE.md.
Dokumen acuan (baca bagian yang relevan saja): docs/prd/prd-a-ui.md, prd-b-backend.md, docs/design/{widget_registry.yaml, tokens.md, data_master.md, receipt_template.md, component_catalog.md, screens/<layar>.md (template: _TEMPLATE.md), redesign/figma_map.md}. Acuan visual: FigCraft lewat MCP (dokumen docs/design/new-design-laurum.figcraft; peta layar ke frame: docs/design/redesign/figma_map.md). Keputusan desain global: docs/design/redesign/decisions.md. Rencana per lapisan: docs/plans/redesign-atomic.md. docs/design/laurum-ready.pen = legacy, BUKAN acuan selama Mode Redesign UI. Pembagian wewenang spec layar dan Figma: lihat Mode Redesign UI, UI-1.

## Platform
Satu basis kode untuk Android dan iOS. Saat ini HANYA Android yang bisa diuji. Jangan menulis kode khusus satu platform tanpa pengecekan Platform. Tandai fitur platform-spesifik "belum diuji di iOS" di spec layar.

## Aturan keras (dicek otomatis)
1. Tampilan HANYA dari widget di widget_registry.yaml, ditambah tiga jenis kelas fitur: (a) *Page = kelas yang menjadi builder rute di app_router.dart atau *_routes.dart, di features/*/pages/; (b) *Sheet = modal sheet atau dialog, di features/*/pages/; (c) *Section = potongan layar milik satu fitur, di features/*/widgets/ (aturan 14). Dilarang membuat widget lain, kelas widget privat (_Foo), atau method pembangun widget (Widget _buildX()). Akhiran Page DILARANG untuk potongan layar yang bukan rute (pakai Section). Pengecualian lain: widget akar di lib/app.dart.
2. Butuh widget yang belum ada? Jika cukup sebagai potongan layar satu fitur, buat Section (tanpa proposal). Jika dipakai dua fitur atau lebih, atau masuk lapisan atoms/molecules/organisms, BERHENTI. Tulis docs/design/proposals/NNN-nama.md (alasan, layar, sketsa API) lalu tanyakan. Jangan membuatnya sendiri.
3. Maksimal 100 baris per file Dart (batas keras 110, kecuali berkas hasil generate). Satu widget publik per file.
4. Tanpa setState dan StatefulWidget, kecuali widget bertanda stateful di registry (AppTextField, AppSearchField). State memakai Riverpod (Notifier/AsyncNotifier), tanpa codegen.
5. Hanya Pages dan Sheets yang membaca provider; Section menerima data lewat konstruktor dan aksi lewat callback (aturan 14). Widget bersama di shared/widgets dilarang mengimpor flutter_riverpod.
6. Impor lapisan: atoms tidak mengimpor lapisan lain; molecules hanya atoms; organisms hanya atoms+molecules; templates tidak mengimpor features.
7. Ikon hanya lewat AppIcon (enum AppIcons di core/icons/app_icons.dart, membungkus Ionicons) atau AppSvg (assets/icons/). Dilarang Icons.*, Icon() langsung, SVG inline.
8. Warna, TextStyle, radius, bayangan hanya di lib/core/theme/. Dilarang Color(0x..), Colors.*, TextStyle() di luar tema.
9. Format uang/berat/tanggal/jam/telepon hanya lewat Formatters. Uang int rupiah, berat int gram. Dilarang double untuk uang.
10. Dilarang print, ignore lint tanpa alasan tertulis, dan menambah dependensi tanpa persetujuan.
11. Data dummy hanya dari fixture di features/*/data/ yang isinya persis docs/design/data_master.md.
12. Jangan menebak versi paket: gunakan flutter pub add dan versi yang di-resolve.
13. Jangan mengubah registry, tema/token, aturan lint, struktur folder, atau PRD tanpa izin pengguna. Jangan menambah fitur di luar PRD (kurir, stok, jatuh tempo, paket layanan, dsb). Catatan: custom_lint sudah dilepas (izin 22 Okt 2026); lint Riverpod terbukti berjalan lewat dart analyze (dua probe negatif; lihat PRD A bagian 13). flutter analyze tetap dijalankan.
14. Section (features/<f>/widgets/<nama>_section.dart): satu Section publik per file, maksimal 100 baris, StatelessWidget, data lewat konstruktor (tipe primitif, domain, atau view-data), aksi lewat callback. Dilarang mengimpor flutter_riverpod dan go_router, dan dilarang mengimpor widgets/ fitur lain. Hanya menyusun widget registry dan Section sefitur. Satu tes widget per Section. Section lama yang masih ConsumerWidget tercatat di tool/section_riverpod_debt.txt; daftar itu hanya boleh menyusut (migrasikan saat berkas disentuh), dilarang menambah.
15. Struktur fitur features/<f>/: pages/ (hanya *_page.dart, *_sheet.dart, *_flow.dart berupa fungsi pembuka dialog/sheet tanpa kelas widget, dan *_routes.dart), widgets/ (*_section.dart), state/ (Notifier, draf, view-data, pemetaan; tanpa impor package:flutter/material.dart dan go_router), data/ (fixture dan repository in-memory).
16. Input dan keyboard (dicek lewat tes): (a) field nominal/jumlah tidak pernah diisi teks "0": kosong dengan hint "0", kosong dihitung 0 saat simpan, tanpa nol di depan (05000); (b) field yang berisi nilai awal bukan nol memakai selectAllOnFocus; (c) Numpad dan stepper: ketukan angka pertama MENGGANTI nilai awal, Backspace pada nilai awal menghapus semuanya; (d) batas minimum tampil sebagai pesan error dan tombol simpan nonaktif, dilarang membulatkan diam-diam (0 menjadi 0,5); (e) setiap layar atau sheet berisi AppTextField atau AppSearchField wajib punya tes keyboard (viewInsets.bottom 300 dp: field yang fokus dan tombol simpan tetap terlihat); (f) sheet hanya lewat AppBottomSheet.show, dilarang showModalBottomSheet langsung.
17. Data pembayaran dan transaksi: (a) PayStatus (belumBayar/dp/lunas) adalah nilai TURUNAN dari total dan pembayaran masuk; dilarang disimpan atau dipilih pengguna; pilihan pengguna hanya Bayar sekarang atau COD (Order.payTerm); (b) order COD dengan sisa tagihan > 0 tidak boleh selesai lewat jalur apa pun (isCompletionHeld); (c) penulisan yang menyentuh lebih dari satu repository (nota+tabungan, batal+tabungan, pembayaran+tabungan, persetujuan usulan) wajib lewat TransactionRunner (R8); (d) kelebihan uang tunai dipilih Kembalian atau Simpan ke tabungan, bukan omzet.
18. Rahasia dan akun: password dan token tidak disimpan di state UI, tidak masuk log, dan tidak muncul di pesan error; field password tersembunyi secara default; pesan reset password dan pendaftaran tidak membocorkan keberadaan akun; Hapus akun hanya dari halaman Kelola akun dengan dua konfirmasi.
19. Persistensi: hanya core/persistence, core/sync, dan features/*/data boleh mengimpor drift, supabase_flutter, flutter_secure_storage, connectivity_plus, workmanager, path_provider; state/, widgets/, pages/, shared/ hanya lewat repository. Skema Drift berubah = migrasi + tes migrasi; skema Postgres berubah hanya lewat supabase/migrations (dilarang mengubah proyek cloud dari agen).
20. Preferensi: dilarang shared_preferences. Preferensi bisnis ke businesses/receipt_settings (sinkron), preferensi perangkat ke local_settings, sesi ke flutter_secure_storage, keadaan layar tidak disimpan.
21. Kontrak repository: setiap antarmuka repository punya satu suite tes kontrak yang dijalankan terhadap InMemory* dan Drift*; implementasi baru tidak boleh lolos tanpa suite itu. ID baris memakai IdGenerator (UUID v4; UUID v5 hanya untuk percobaan ulang idempoten); dilarang membuat ID dari rangkaian teks atau hitungan.
22. Rahasia: kunci service_role, token, dan berkas .env tidak masuk repo; aplikasi hanya memakai URL dan kunci publik lewat --dart-define; Edge Function memakai secrets Supabase.

## Mode Redesign UI (DIJEDA; layar sisa dikerjakan nanti)
Saat tugas backend (Mode Backend di bawah), UI-6 dan UI-30 sampai UI-36 TIDAK berlaku. Bagian ini aktif lagi hanya bila pengguna meminta melanjutkan redesign layar.
Tujuan: menerapkan desain baru dari Figma ke UI yang sudah ada. Murni tampilan (tata letak, posisi, gaya). Perilaku, data, dan alur DILARANG berubah. Aturan keras 1-22 tetap berlaku penuh; tidak ada pengecualian selain yang tertulis di bagian ini. Redesign dikerjakan per IRISAN LAYAR dengan urutan atomic di dalam tiap irisan (UI-21). Mode ringkas UI-30 sampai UI-36 berlaku: kerja langsung, sedikit dokumen, sedikit commit.

Prasyarat setiap sesi (gagal = berhenti dan lapor, jangan menebak):
- git branch --show-current menunjukkan branch UI, bukan main/master.
- MCP FigCraft terhubung (aplikasi FigCraft terbuka dan MCP aktif sesuai opencode.json; uji dengan membaca satu frame yang diminta). Dilarang menebak desain dari ingatan, .pen lama, atau tangkapan layar lama.

Sumber kebenaran:
UI-1. Figma menang untuk tata letak, urutan, spacing, dan hierarki visual. Spec layar dan PRD menang untuk perilaku, data, aksi, validasi, dan teks pesan. Selisih dicatat di bagian "Selisih desain" pada spec layar; bagian tata letak spec layar diperbarui mengikuti Figma.
UI-2. Kode keluaran alat Figma (React, Tailwind, HTML, CSS) hanya referensi struktur dan nilai. Dilarang disalin atau ditiru kelas demi kelas; terjemahkan ke Flutter lewat widget_registry.yaml dan token.
UI-3. Figma hanya DIBACA. Dilarang membuat, mengubah, memindah, atau menghapus node, dan dilarang memakai tool tulis, auto-fix, atau lint-fix FigCraft, kecuali pengguna memintanya eksplisit pada sesi itu.
UI-4. Peta layar ke frame ada di docs/design/redesign/figma_map.md (layar, frame/URL, status, selisih). Pengguna memberi frame per sesi; catat di sana. Dilarang menebak frame.

Zona:
UI-5. BOLEH diubah: susunan widget di features/*/pages/ (pembacaan provider dan pemanggilan notifier tidak disentuh, lihat UI-8) dan features/*/widgets/, lib/shared/widgets/ (atoms sampai templates; hanya lewat UI-13 dan UI-21), tes widget (UI-18), lib/core/theme/ dan docs/design/tokens.md (hanya lewat UI-12), assets/ yang dipakai desain, bagian tata letak spec layar, figma_map.md, STATE.md. decisions.md hanya diisi pengguna (UI-22).
UI-6. BEKU (dilarang diubah tanpa izin eksplisit pengguna): features/*/state/, features/*/data/, core/persistence, core/sync, supabase/, tool/, app_router.dart dan *_routes.dart (path, nama rute, parameter), Formatters, TransactionRunner, IdGenerator, aturan lint, docs/prd, API widget_registry.yaml (nama dan parameter yang ada; parameter opsional baru berdefault hanya lewat UI-13), dependensi di pubspec.yaml, dan semua tes non-widget (state, data, kontrak repository, migrasi). Struktur navigasi (jumlah tab, tujuan rute) tetap; hanya tata letak bar navigasi yang boleh berubah.

Paritas fungsi (inti mode ini):
UI-7. Sebelum menulis kode sebuah layar, tulis tabel "Paritas redesign" di spec layarnya: semua data yang dibaca layar, semua aksi/callback, semua keadaan tampil (kosong, memuat, error, tertahan COD, dsb), dan semua Key yang dipakai tes. Setelah implementasi, centang satu per satu; tiap butir harus ada di UI baru. Tabel ringkas (satu baris per butir, tanpa narasi), dibuat sekali, tidak ditulis ulang saat koreksi.
UI-8. Sumber data dan aksi sama persis: provider yang sama, method yang sama, argumen yang sama, urutan pemanggilan yang sama. Section boleh dipecah atau digabung, tetapi data dan callback-nya tetap. Butuh data atau aksi baru dari state = berhenti dan tanya (state beku).
UI-9. Elemen di Figma tanpa dukungan PRD/state (tombol, filter, kartu, data baru): JANGAN dibuat, termasuk tombol mati atau data palsu. Catat di "Selisih desain" lalu tanya.
UI-10. Fungsi yang ada di aplikasi tetapi tidak tampak di Figma: JANGAN dihapus. Pertahankan di UI, catat selisih, tanya letaknya.
UI-11. Key, urutan fokus form, aturan input (aturan 16), dan validasi tidak berubah. Setiap layar dengan field tetap lolos tes keyboard (16e) pada tata letak baru.

Token, widget bersama, aset:
UI-12. Nilai Figma dipetakan ke token yang ada. Selisih kecil: pakai token terdekat dan catat. Tidak ada yang cocok: jangan hardcode (aturan 8) dan jangan ubah tema sendiri; tulis docs/design/proposals/NNN-token-<nama>.md (tabel token lama ke baru, layar terdampak) lalu tunggu persetujuan. Setelah disetujui, ubah hanya lib/core/theme/ dan tokens.md sesuai proposal. Token desain bersifat GLOBAL: dilarang membuat namespace token per layar atau per fitur (contoh terlarang: AppAuth*, AppColors.auth*). Perubahan token dikerjakan sebagai langkah tersendiri dengan proposal singkat (UI-21), bukan diselipkan saat mengerjakan halaman.
UI-13. Perubahan tampilan widget di widget_registry.yaml (gaya, ukuran, padding, varian baru) berdampak ke banyak layar: satu proposal PER IRISAN LAYAR (UI-21) yang memuat semua komponen bersama baru/berubah untuk layar itu, maksimal 30 baris: widget terdampak, varian baru, layar yang bergeser. API publik: nama dan parameter yang ada tidak berubah; parameter opsional baru berdefault boleh. Widget baru: aturan 2.
UI-14. Ikon Figma dipetakan ke AppIcons. Ada padanan Ionicons = tambah entri dan catat; tidak ada = SVG di assets/icons lewat AppSvg, catat sumbernya. Font baru atau paket baru = proposal (aturan 10).
UI-15. Teks dan angka contoh di Figma BUKAN data: dilarang disalin ke fixture (aturan 11) atau di-hardcode di widget. Label UI mengikuti spec; label diubah hanya bila tertulis di Figma dan dicatat di spec layar.
UI-16. Utang Section ConsumerWidget (tool/section_riverpod_debt.txt): selama mode ini JANGAN dimigrasikan kecuali pengguna meminta, karena migrasi menyentuh pembacaan state. Tetap dilarang menambah.
UI-17. Token akses Figma dan kredensial MCP lain hanya lewat environment variable di mesin pengguna. Dilarang ada di opencode.json, AGENTS.md, atau berkas lain yang masuk repo (aturan 22).

Tes dan selesai:
UI-18. Tes perilaku tidak boleh diubah. Tes widget Section/Page boleh disesuaikan hanya pada finder dan struktur visual; dilarang menghapus, melemahkan, atau men-skip assertion perilaku. Laporkan setiap tes yang diubah beserta alasannya.
UI-19. Satu layar selesai = (a) dart run tool/check_all.dart hijau SEKALI di akhir irisan, bukti cukup perintah dan angka tes; (b) git diff --name-only terhadap dasar irisan tidak memuat zona beku (tampilkan keluarannya); (c) tabel paritas penuh. Bukti visual utama = golden test komponen/layar yang disentuh. Screenshot emulator HANYA atas permintaan pengguna (maksimal 2 per layar: normal dan keyboard bila ada field); tanpa itu tulis "visual belum diverifikasi manual" di STATE.md dan pengguna yang memeriksa.
UI-20. Berhenti dan tanya bila: perlu mengubah zona beku, perlu state/data baru, desain menuntut perilaku baru, paritas tidak terpenuhi, keputusan UI-22 belum terisi, urutan atomic di dalam irisan (UI-21) akan dilanggar, atau check_arch gagal karena desain. Dilarang mengakali pemeriksaan (melonggarkan check, memindah logika ke Section, dan sejenisnya).

Urutan atomic (gerbang):
UI-21. Lapisan 0-2 (keputusan, token, atoms) selesai; berubah lagi hanya bila desain menuntut (proposal singkat). Setiap layar = SATU IRISAN: (a) komponen bersama baru yang dibutuhkan, dari bawah ke atas (molecule, organism, template), lalu (b) Page/Section. Satu proposal singkat per irisan bila ada komponen bersama baru (aturan 2 tetap), satu persetujuan, satu commit. Irisan tanpa komponen baru tidak butuh proposal. Koreksi tata letak dari pengguna dikerjakan langsung, tanpa proposal baru, selama tidak menambah komponen bersama, token, atau dependensi.
UI-22. Keputusan desain global ada di docs/design/redesign/decisions.md (sudah terisi) dan hanya diubah pengguna. Nilai yang belum ada di sana: berhenti dan tanya, jangan memilih sendiri.
UI-23. [SELESAI] Utang token auth sudah dimigrasikan. Namespace token per layar atau per fitur tetap dilarang (UI-12).
UI-24. Section dilarang membuat kontrol atau dekorasi sendiri: Material, InkWell, GestureDetector, ColorFiltered, BoxDecoration/DecoratedBox/Container berdekorasi, Stack+Positioned dekoratif. Tombol = AppButton/AppIconButton, kartu = AppCard atau organisme, pemisah = AppDivider atau molekul, dan seterusnya. Tidak ada padanan = aturan 2 (proposal), bukan membuat sendiri. Tata letak murni (Padding, Align, Column, Row, Expanded, Flexible, SizedBox) tetap boleh.
UI-25. Pola visual atau struktur yang sama di dua Section atau lebih, termasuk dalam satu fitur, wajib diangkat menjadi molekul/organisme lewat proposal lapisan. Dua Section yang hanya beda teks adalah satu komponen dengan parameter.
UI-26. Angka spacing/ukuran literal di Section dilarang (SizedBox(height: 12), EdgeInsets literal): pakai AppSpacing, AppGap, atau AppDimensions. Nilai yang belum ada diusulkan di proposal lapisan token.
UI-27. Page memakai template di shared/widgets/templates. Scaffold, Stack, atau SingleChildScrollView langsung di Page dilarang; butuh slot baru (mis. hero) = ubah template lewat proposal lapisan 5.
UI-28. Golden: perbarui hanya golden komponen/layar yang disentuh irisan. Golden layar lama yang bergeser akibat komponen bersama yang disetujui boleh diperbarui langsung dan dilaporkan SATU baris di STATE.md (jumlah dan layar); tanpa proposal golden terpisah.
UI-29. [SELESAI] Auth dirapikan menjadi komposisi murni (5c0efcf).

Mode ringkas (hemat waktu dan token):
UI-30. Frame Figma dibaca SATU kali per layar dan diringkas ke spec layar (elemen ke widget registry). Dilarang membaca ulang frame yang sama. Gambar/screenshot Figma hanya bila struktur node tidak cukup, maksimal 1 per frame.
UI-31. Saat mengedit pakai dart format, flutter analyze <path yang berubah>, flutter test <berkas terarah>, dan dart run tool/check_arch.dart. check_all penuh hanya di akhir irisan (UI-19); jangan mengulang suite penuh setelah koreksi kecil yang tes terarahnya hijau, kecuali sebelum commit akhir.
UI-32. Satu commit per irisan (feat(ui)) berisi kode, tes, golden, spec, dan STATE.md. Satu commit fix(ui) per putaran koreksi pengguna. Dilarang commit terpisah untuk docs/state; wip: hanya sebelum berhenti dalam keadaan belum hijau.
UI-33. Dokumen per irisan hanya: proposal singkat (bila ada komponen bersama baru), spec layar (paritas dan selisih), STATE.md. Dilarang membuat plan, audit, riwayat, atau proposal golden/koreksi baru.
UI-34. Handoff: pengguna sering berpindah agent, jadi STATE.md adalah satu-satunya sumber lanjut, maksimal 60 baris, format tetap: Sesi aktif (layar, frame, dasar commit); Status irisan (komponen, Section, verifikasi); Keputusan pengguna terbaru; Belum di-commit; Langkah berikutnya (maksimal 5); Blocker; Bukti terakhir (perintah dan angka tes). Diperbarui di akhir irisan, sebelum berhenti, atau saat pengguna bilang pindah agent, bukan tiap langkah. Lebih dari 60 baris = arsipkan bagian lama ke docs/progress/state-history-<tanggal>.md.
UI-35. Kerjakan hanya layar/frame yang diminta di sesi ini. Dilarang memperbaiki hal lain "sekalian" (layar lain, refactor, utang lama) kecuali memblokir; catat sebagai saran di STATE.md. Fitur, state, atau dependensi baru: berhenti dan tanya SATU kali; jawaban pengguna dicatat sebagai izin spesifik.
UI-36. Langkah yang sama gagal dua kali (tool MCP, SDK, tes): berhenti, tulis blocker di STATE.md, dan lapor; jangan mencoba pola ketiga. Skrip SDK Windows (. ./tool/windows_native_sdk.ps1) cukup sekali per sesi.

## Mode Backend di atas desain baru (AKTIF di branch backend-newdesign)
Tujuan: melanjutkan backend (PRD B) di atas UI baru. Aturan keras 1-22 tetap berlaku. Branch kerja: backend-newdesign (dari newdesign). Dilarang push atau merge ke branch lain tanpa izin pengguna. Mode ini tidak membaca Figma.
BE-1. Boleh disentuh: state/, data/, core/persistence, core/sync, supabase/migrations, dan pembacaan provider di Page/Sheet, sesuai PRD B. DILARANG mengubah tampilan: token, shared/widgets, gaya Section, golden. Butuh perubahan tampilan agar sebuah aksi bisa tersambung: pakai komponen yang ada; selain itu berhenti dan tanya.
BE-2. Aksi yang ada di desain lama DAN baru dengan tujuan sama WAJIB tetap bekerja dengan logika yang sama. Tes perilaku tidak boleh dilemahkan atau dihapus.
BE-3. Setiap layar yang disambungkan: isi baris di docs/progress/PARITY.md (aksi, ada di lama/baru, sumber logika, tujuan beserta sumbernya, keputusan). Tujuan diambil dari PRD, spec layar, dan proposal. Tanpa sumber = BE-7.
BE-4. Aksi dihapus di desain baru: (a) tujuannya masih dibutuhkan PRD: harus tetap terjangkau di tempat lain pada desain baru; tempat tidak jelas = tanya penempatan; (b) digantikan aksi baru: petakan logikanya ke aksi pengganti; (c) sengaja dibuang (alasan tertulis di spec/proposal): lepas dari UI, tetapi JANGAN hapus logika, state, atau tes sampai pengguna meminta.
BE-5. Aksi ditambah di desain baru: (a) tujuan ada di PRD dan sumber datanya ada di repository: sambungkan; (b) tujuan ada di PRD tetapi sumber data belum ada: kerjakan sebagai tugas backend terpisah (kontrak repository, tes, migrasi bila perlu); (c) tujuan tidak ada di PRD: jangan implementasikan, catat, dan tanya.
BE-6. Elemen berbasis data contoh atau fixture (mis. nilai akurasi AI contoh) tidak boleh tampil sebagai data nyata di build backend: sambungkan ke sumber nyata atau jangan dirender. Catat di PARITY.md.
BE-7. Berhenti dan tanya bila: skema atau migrasi baru, penghapusan kode atau tes backend, perilaku uang (pembayaran, COD, kembalian, tabungan), auth/keamanan/data pengguna, penempatan UI tidak jelas, atau tujuan tidak ditemukan di PRD, spec, dan proposal.
BE-8. Verifikasi: method repository baru = suite kontrak InMemory* dan Drift* (aturan 21); skema berubah = migrasi + tes migrasi (aturan 19); check_all sekali per tugas; alur uang diuji asap oleh pengguna di backend sungguhan (Supabase lokal) sebelum dianggap selesai.
BE-9. Handoff: STATE.md (format UI-34) dan PARITY.md diperbarui di akhir tugas; satu commit per tugas backend.

## Mode Integrasi AI WhatsApp (B7) (AKTIF di branch ai-whatsapp)
Tujuan: pesan WhatsApp pelanggan dibaca worker, disaring AI, masuk sebagai usulan (ai_proposals) ke akun pemilik yang benar, lalu muncul di aplikasi untuk disetujui atau ditolak (PRD B 12). Rencana, nama, kontrak, dan fase: docs/plans/B7-ai-integrasi.md (baca hanya bagian fase yang dikerjakan). Mode ini MENUMPANG Mode Backend: BE-1 sampai BE-9 dan aturan keras 1-22 tetap berlaku; AI-1 sampai AI-12 hanya menambah. Branch kerja: ai-whatsapp (dari backend-newdesign, dibuat pengguna). git branch --show-current harus ai-whatsapp; main/master/newdesign/backend-newdesign = berhenti dan lapor. Dilarang push atau merge tanpa izin. Mode ini tidak membaca Figma.
AI-1. SATU FASE per sesi (B7a, B7b, dst). Selesai satu fase = berhenti di GATE-nya: perbarui STATE.md (UI-34) dan INDEX.md, commit, lapor, tunggu pengguna. Dilarang memulai fase berikutnya. Prompt fase berikutnya ditulis SETELAH fase ini selesai, memakai temuan nyata, bukan sebelumnya.
AI-2. Batas cloud (aturan 19 dan supabase/README.md): agen HANYA bekerja di Supabase LOKAL (Docker). Dilarang supabase link, db push, --remote, functions deploy, secrets set ke proyek cloud, atau memakai URL/kunci cloud. Penerapan ke cloud dilakukan pengguna; agen menulis langkah persisnya di docs/progress/b7<huruf>.md (perintah, urutan, cara memeriksa hasil, cara membatalkan). Migrasi hanya maju dan aditif: tanpa DROP, TRUNCATE, atau perubahan tabel yang sudah ada.
AI-3. Rahasia tidak lewat agen: dilarang meminta, membaca, mencetak, atau menempelkan nilai API key LLM, kunci Supabase cloud, kunci Evolution, webhook secret, atau URL tunnel ke chat, log, tes, atau berkas yang masuk repo. Saat fase butuh kunci: berhenti di GATE, sebut NAMA variabel, TEMPAT menyimpannya (tabel Rahasia di plan), dan LANGKAH pengguna; lanjut setelah pengguna menjawab "sudah", tanpa nilai. Aplikasi tetap hanya memakai URL dan kunci publik lewat --dart-define (aturan 22).
AI-4. Isolasi pemilik (inti mode ini): (a) owner_id usulan TIDAK PERNAH berasal dari LLM atau isi pesan; server menentukannya dari wa_connections.instance_id yang dipetakan saat penautan dari JWT pemilik. (b) LLM hanya mengubah teks menjadi JSON terstruktur: tanpa tool, tanpa akses database, tanpa melihat owner_id. Nomor pengirim diambil node biasa dari webhook, bukan dari LLM. (c) Worker menulis usulan hanya lewat satu RPC service-role yang memvalidasi bentuk data, menolak instance_id tak dikenal, dan idempoten (unik owner_id + wa_message_id). (d) Klien tidak punya INSERT ke ai_proposals; RLS: baca milik sendiri, ubah hanya kolom keputusan dan kolom yang diedit pemilik. (e) Tes pgTAP lintas akun wajib: pemilik B tidak bisa membaca atau mengubah usulan A, dan RPC dengan instance A tidak pernah menulis ke B.
AI-5. AI hanya MEMBACA. Dilarang kode atau flow yang mengirim pesan WhatsApp (send, reply, presence, tanda baca) di aplikasi, Edge Function, maupun worker. Grup, pesan sendiri, non-teks, dan pesan lebih lama dari connected_at dibuang sebelum LLM. Pesan mentah tidak disimpan utuh: hanya source_text usulan order (PRD A); pesan non-order tidak disimpan dan tidak masuk log.
AI-6. Model tetap satu: tabel dan kolom mengikuti domain Proposal (lib/core/domain/proposal.dart) dan PRD B 5/12; nama ai_proposals dan wa_connections. Kolom tambahan (wa_message_id, chat_id, confidence, dst) diusulkan di B7a dan disetujui pengguna (BE-7) sebelum migrasi. Persetujuan usulan tetap lewat TransactionRunner (aturan 17c) dengan ID order UUID v5 turunan proposal (PRD B 3.3); tidak ada perubahan perilaku uang.
AI-7. Penyambungan aplikasi mengikuti pola yang ada (aturan 19 dan 21): ProposalRepository nyata punya suite kontrak InMemory dan Drift; skema Drift berubah = migrasi + tes migrasi. FakeWhatsappConnection (default connected), proposalSeedProvider demo, dan akurasi demo TIDAK boleh tampil sebagai data nyata di build backend (BE-6): sambungkan ke sumber nyata atau jangan dirender, dan catat di PARITY.md. Build dummy (main_dummy) tetap berjalan dengan data dummy.
AI-8. Tanpa perubahan tampilan (BE-1). Penautan lewat kode pasangan (nomor telepon lalu kode 8 karakter) butuh input dan tampilan yang belum ada di layar Hubungkan WhatsApp (spec 28 hanya QR; QR tidak bisa dipindai dari HP yang sama): berhenti dan tanya SATU kali dengan usulan penempatan memakai komponen yang ada. Dilarang membuat widget baru.
AI-9. Worker (Evolution API + n8n) hidup di repo TERPISAH laurum-infra (PRD B 3.1), bukan di repo ini. Di repo ini hanya: migrasi, Edge Function dan tesnya, kode aplikasi, dan dokumen. Dilarang menaruh compose, workflow n8n, atau .env worker di sini. Kontrak antar-repo (payload, bentuk JSON, kode galat RPC) hanya ada di docs/plans/B7-ai-integrasi.md bagian Kontrak; perubahan kontrak = berhenti dan tanya.
AI-10. Edge Function mengikuti pola supabase/functions/delete-account: handler.ts murni + tes, autentikasi diverifikasi ke server (/auth/v1/user) bukan dengan membaca klaim JWT, galat tanpa isi upstream, entri di supabase/config.toml. URL Evolution (Quick Tunnel berubah tiap restart) adalah secret fungsi, bukan konstanta kode.
AI-11. Verifikasi per fase dengan bukti perintah dan angka: check_all (Dart), supabase test db, npm test --prefix supabase. Bagian worker dan WhatsApp dibuktikan lewat tes asap pengguna di GATE (kirim chat dari HP kedua), bukan klaim agen. Sampel chat uji berasal dari pengguna dan sudah disamarkan; dilarang mengarang sampel lalu melaporkan angka akurasi.
AI-12. Berhenti dan tanya (tambahan BE-7): kunci, akun, atau layanan berbayar baru; dependensi pubspec/npm baru; skema di luar yang disetujui B7a; jalur WhatsApp selain Evolution API; menyimpan pesan mentah; atau apa pun yang membuat agen mengirim pesan.

## Versi aplikasi (wajib)
`version:` di pubspec.yaml naik pada setiap perubahan penting (fitur, perbaikan
perilaku, atau perubahan UI yang terlihat): patch untuk perbaikan, minor untuk fitur.
Format `x.y.z+n`, n selalu +1. Setelah menaikkan, perbarui SEMUA tempat versi
ditampilkan atau ditulis sebagai versi saat ini: subtitle `Laurum vX.Y.Z` di
lib/features/settings/widgets/settings_header_section.dart, tes settings_page_test.dart
dan settings_redesign_test.dart, docs/design/screens/19-pengaturan-akun.md, dan
STATE.md. Catatan historis (proposal, prompt, dan log docs/progress seperti
"APK 1.0.3+4") TIDAK diubah. Sebutkan versi baru di laporan akhir dan commit.

## Skill dan memori (ringkas; detail di SKILLS.md)
- Pilih skill lewat tabel niat di SKILLS.md, sekali di awal tugas. Tugas kecil (sekitar 20 baris atau kurang), status, dan pertanyaan singkat tidak perlu skill.
- Subagen, eksekusi paralel, dan git worktree MATI kecuali pengguna memintanya.
- Memori codebase dan AI memory: cari dulu sebelum membuka berkas atau bertanya. Hal yang penting bagi agen lain WAJIB juga ditulis di repo (STATE.md), bukan hanya di memori alat.

## Selesai dan handoff
- Selesai = dart run tool/check_all.dart hijau, dengan bukti keluarannya. Tanpa bukti, belum selesai.
- Di akhir tugas (Mode Redesign UI: akhir irisan, UI-32), saat usage menipis, atau sebelum berhenti: perbarui docs/progress/STATE.md, commit (wip: bila belum hijau), dan laporkan commit terakhir serta langkah berikutnya. Jangan push atau merge tanpa izin.
- Kerjakan satu kelompok widget atau satu layar per sesi, lalu berhenti menunggu tinjauan.
- Mode Redesign UI: format STATE.md mengikuti UI-34.

## Perintah
flutter run -t lib/main_dummy.dart      # data dummy
dart run tool/check_all.dart            # format, analyze, check_arch, test, repo_map