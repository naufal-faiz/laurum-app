# Antrean prompt (urut)

Seri R (revisi hasil uji HP, 25 Okt 2026) dikerjakan lebih dulu, berurutan R0 sampai R7; daftar revisi lengkap di docs/revisi/REVISI-01.md. Setelah R7, lanjut No 18. Backend (4 Nov 2026): setelah No 21 kerjakan BP0, lalu B1a-B1f (B0 setelah B1f, karena hasil B1 langsung terlihat di HP); rencana di docs/backend/ROADMAP.md. Baris berstatus MENUNGGU jangan diambil. Seri R kedua (2 Nov 2026: R8-R10, daftar di docs/revisi/REVISI-02.md) dikerjakan SEBELUM No 21.

Cara memakai: tempel prompt LANJUT di bawah ke agen setiap kali. Agen mengambil baris pertama berstatus BELUM atau SEDANG, mengerjakannya, mengubah statusnya sendiri, lalu berhenti. Jika ada koreksi, jelaskan ke agen, lalu jalankan LANJUT lagi.

```
LANJUT. Ikuti AGENTS.md dan SKILLS.md. Baca docs/prompts/_COMMON.md, lalu docs/prompts/INDEX.md. Ambil baris pertama berstatus BELUM atau SEDANG, baca berkas promptnya, dan kerjakan persis sesuai itu. Setelah selesai ikuti bagian Penutup di _COMMON.md (ubah status di INDEX.md, perbarui STATE.md, commit), lalu berhenti.
```

| No | Berkas | Isi | Status | Tinjau / tindakanmu |
| --- | --- | --- | --- | --- |
| 1 | (fase-0.md) | Inisiasi | SELESAI kecuali lint Riverpod dan Android SDK | Pasang Android SDK sebelum No 21 |
| 2 | (fase-1.md) | Atoms A, B, C | SELESAI | |
| 3 | (fase-1-molecules.md) | Molecules (21) | SELESAI | Tinjau Widgetbook |
| 4 | 10-domain-core.md | Enum, model, logika murni + tes | SELESAI (2026-10-23) | Tinjau kontrak domain dan baseline laporan |
| 5 | 11-data-dummy.md | Fixture, repository in-memory, provider | SELESAI (2026-10-23) | Audit 146 tes hijau; tinjau pelengkap DATA MASTER dan batas baseline |
| 6 | 12-organisms-1.md | Organisms 1 (9) | SELESAI (2026-10-24) | 9 widget, 170 tes hijau; tinjau selisih visual di fase-1.md |
| 7 | 13-organisms-2.md | Organisms 2 (8) + ReceiptFormatter | SELESAI (2026-10-24) | 8 widget, 200 tes hijau; tinjau ReportSummary dan modal |
| 8 | 14-templates.md | Templates (5), penutup Fase 1 | SELESAI (2026-10-24) | **Tinjau seluruh Widgetbook (60 widget)** |
| 9 | 20-antrean.md | Kerangka navigasi + Antrean - Beranda | SELESAI (2026-10-24) | Coba di HP/emulator; tinjau FAB dan chip gulir |
| 10 | 30-transaksi-a.md | Pilih Layanan, Buat Transaksi, Input Berat, Tambah Pelanggan Cepat | SELESAI (2026-10-24) | Tinjau alur transaksi dan sheet keyboard |
| 11 | 31-printer.md | Printer dan Struk, PrintService palsu | SELESAI (2026-10-24) | Tinjau koneksi palsu, pratinjau, dan simpan pengaturan |
| 12 | 32-transaksi-b.md | Pembayaran, Nota Tersimpan | SELESAI (2026-10-24) | **Coba alur nota lengkap**; tinjau atomicity tabungan |
| 13 | 40-order.md | Detail Order, Edit Order, Riwayat Nota | SELESAI (2026-10-24) | Tinjau alur batal/edit dan sheet Catat pembayaran |
| 14 | 50-pelanggan-a.md | Daftar, Detail, Edit Pelanggan | SELESAI (2026-10-24) | check_all hijau, 285 tes; tinjau Detail/Edit dan keyboard di HP |
| 15 | 51-pelanggan-b.md | Setor Tabungan, Riwayat Tabungan, Impor Kontak | SELESAI (2026-10-24) | check_all hijau, 292 tes; tinjau setoran, riwayat, dan impor kontak di HP |
| 16 | 60-laporan.md | Laporan Ringkasan, Daftar Piutang | SELESAI (2026-10-25) | check_all hijau, 301 tes; tinjau ringkasan periode dan daftar piutang di HP |
| 17 | 70-lainnya-a.md | Pengaturan dan Akun, Layanan, Info Usaha | SELESAI (2026-10-25) | check_all hijau, 310 tes; tinjau Pengaturan, Layanan, dan Info Usaha di HP |
| R0 | R0-struktur-section.md | Revisi: kategori Section, struktur fitur, check_arch (tanpa perubahan perilaku) | SELESAI (2026-10-25) | 38 Page->Section, 50 berkas state, 317 tes hijau; tinjau daftar utang di tool/section_riverpod_debt.txt - 26 berkas |
| R1 | R1-input-keyboard.md | Revisi 1,2,3,10: keyboard, angka awal, berat | SELESAI (2026-10-25) | Fondasi keyboard, diskon, berat/jumlah, nominal, audit 14 layar + numpad T/A; koreksi teks desimal, 355 tes hijau. Catatan: docs/progress/r1-input-keyboard.md |
| R2 | R2-navigasi-beranda.md | Revisi 9,11: tombol Transaksi di tengah nav, Beranda antrean aktif | SELESAI (2026-10-30) | 366 tes hijau di perangkat lama; PRD disinkronkan dengan izin pengguna, pemeriksaan manual Android dikonfirmasi |
| R3 | R3-transaksi.md | Revisi 4,5: FAB Pilih Layanan, tombol tambah pelanggan | SELESAI (2026-10-31) | check_all 387 tes hijau; dua golden R3 ditinjau/diperbarui, lihat docs/progress/r3-transaksi.md |
| R4 | R4-status-order.md | Revisi 6: pengaturan Pakai status order | SELESAI (2026-10-31) | Toggle/checkout/Antrean/Detail/cetak tervalidasi, check_all 428 tes hijau; AI masih placeholder 80, policy awal kedua source diuji |
| R5 | R5-laporan-rentang.md | Revisi 8,13,14: rentang tanggal, Ekspor di atas | SELESAI (2026-10-31) | Kalender id_ID, custom aktual termasuk pengeluaran tersimpan (izin pengguna), Ekspor di header; 443 tes hijau, dua golden ditinjau |
| R6 | R6-laporan-nota.md | Revisi 7,8,13: daftar nota di Laporan, hapus Riwayat Nota | SELESAI (2026-10-31) | Daftar nota per range/pencarian/filter, CSV nota, /transaksi dihapus; 445 tes hijau. Tinjau rekonsiliasi preset baseline vs daftar aktual |
| R7 | R7-pelanggan-akun.md | Revisi 12,15: tombol Pelanggan baru di atas, tombol Keluar | SELESAI (2026-10-31) | Aksi pelanggan di atas responsif, Keluar destructiveOutline + ikon logout, ConfirmModal destruktif; 447 tes hijau. Tinjau di HP |
| 18 | 71-lainnya-b.md | Daftar dan Catat Pengeluaran | SELESAI (2026-10-31) | 473 tes hijau; simpan/hapus/kategori/foto palsu dan Laporan reaktif; tinjau perangkat |
| 19 | 80-ai.md | Layar AI (dummy) | SELESAI (2026-10-31) | 510 tes hijau; detail/approve/tolak/batal, pelanggan baru, riwayat dan status R4; fixture tersinkron atas izin pengguna |
| 20 | 90-auth-sinkron.md | Masuk Google (dummy), Sinkronisasi, Akun | SELESAI (2026-10-31) | 535 tes hijau; guard/onboarding, pending/sync/retry/offline, logout dan hapus dua langkah dengan cleanup dummy |
| R8 | R8-transaksi-atomik.md | Revisi 2 Nov: TransactionRunner lintas repository (fondasi) | SELESAI (2026-11-02) | 544 tes hijau; rollback nota/tabungan/usulan/cleanup akun dan retry teruji |
| R9 | R9-pembayaran-cod.md | Revisi 2 Nov 1,2,6,7,8: COD, kembalian/tabungan, tombol Cetak/Ke antrean, Catat pembayaran | SELESAI (2026-11-02) | 580 tes hijau; COD kedua mode, uang lebih, tiga pintu Catat bayar, rollback, keyboard dan golden; tinjau Android |
| R10 | R10-akun.md | Revisi 2 Nov 3,4,5: Masuk email, Daftar, Lupa password, Kelola akun | SELESAI (2026-11-02) | check_all 639 tes hijau; auth dummy, profil/password, reset 60 detik, cleanup/rollback, keyboard dan golden; tinjau Android |
| 21 | 100-penyelesaian.md | Audit, aksesibilitas, alur akhir, APK | SELESAI (2026-11-04) | check_all 688 tes; 34 rute 320px/1,3x, alur penerimaan, audit .pen/state/keyboard; APK final dibangun, dipasang dan dijalankan di Samsung Android 12. Catatan: progress/fase-ui.md |
| BP0 | BP0-persiapan-backend.md | Backend: IdGenerator, tes kontrak, antarmuka rentang, local_settings, aturan 19-22 | SELESAI (2026-11-04) | check_all 719 tes; 28 titik ID, 7 kontrak repository + 1 runner, counter rollback dan rentang. Audit: docs/progress/bp0-id.md |
| B1a | B1a-drift-fondasi.md | Drift: database per akun, tabel, outbox, runner | SELESAI (2026-11-04) | check_all 740 tes; 16 tabel/skema v1, isolasi akun, outbox atomik, savepoint dan kontrak BP0. Lihat docs/progress/b1a-drift-fondasi.md |
| B1b | B1b-drift-pelanggan.md | Drift: pelanggan dan tabungan | SELESAI (2026-11-04) | check_all 759 tes; kontrak dua backend, outbox atomik, skema v2 dan indeks prefiks. Lihat docs/progress/b1b.md |
| B1c | B1c-drift-usaha-layanan.md | Drift: usaha, struk, layanan, pengaturan lokal | SELESAI (2026-11-04) | check_all 781 tes; kontrak dua backend, outbox/rollback atomik, printer lokal dan golden tetap. Lihat docs/progress/b1c.md; AI preferences tetap InMemory sampai B7 |
| B1d | B1d-drift-order-pembayaran.md | Drift: order, pembayaran, nomor nota, alur atomik | SELESAI (2026-11-04) | check_all 848 tes; kontrak dua backend, rollback tiap alur/counter/outbox, skema v3. Benchmark Windows memory p95 15,018 ms; lihat docs/progress/b1d.md |
| B1e | B1e-drift-pengeluaran-laporan.md | Drift: pengeluaran dan Laporan dari ledger | SELESAI (2026-11-04) | check_all 869 tes; angka ledger disetujui, DATA MASTER/golden/CSV sesuai, schema v4, kontrak dua backend, rollback foto dan benchmark bulan. Lihat docs/progress/b1e.md |
| B1f | B1f-drift-penyambungan.md | Drift: sambung ke aplikasi, seed demo, persistensi | SELESAI (2026-11-05) | check_all 882 tes; default Drift, seed UUID, akun/outbox/lifecycle, benchmark Android 5.000 nota 614–728ms; APK utama terpasang dan DB bertahan setelah restart. Lihat docs/progress/b1f.md |
| B0 | B0-supabase.md | Supabase lokal: skema, RLS, RPC, Auth, tes RLS | SELESAI (2026-11-05) | CLI3.0.0; reset exit0, pgTAP140 PASS, handler6 PASS, runtime Auth/Storage/Edge PASS, check_all882 hijau. Docker di E:, cache Edge dipulihkan. Lihat docs/progress/b0.md; B2 perlu prompt dan keputusan edit item |
| B2a | B2a-sync-contract.md | SyncEngine: kontrak server grup atomik + pull aman | SELESAI (2026-11-06) | Wire schema5; migrasi baru (4 B0 utuh); item mutable sebelum final, grup atomik/fragmen/receipt, retry idempoten, pull tuple UTC6; pgTAP219 PASS, runtime1 PASS, check_all882 hijau. Lihat docs/progress/b2a.md |
| B2b | B2b-sync-engine.md | Drift v5: metadata grup, receipt/konflik, SyncEngine transport palsu | SELESAI (2026-11-07) | check_all906 hijau; grup per transaksi, legacy eksplisit, fragmen/hash, retry receipt, konflik; kontrak store Drift+InMemory. Lihat docs/progress/b2b.md |
| B2c | B2c-supabase-adapter.md | Adapter Supabase, push/pull nyata dua akun, pemetaan seluruh tabel | SELESAI (2026-11-07) | check_all928 hijau; push/pull RPC, kursor tuple, 13 tabel, ack/konflik, koordinator push-lalu-pull; tes integrasi dua akun nyata LULUS (pgTAP219 PASS); path foto lokal tidak dikirim dan tidak dihapus pull. Lihat docs/progress/b2c.md |
| B2d | B2d-sync-scheduler.md | Pemicu sinkron: debounce, retry backoff, koneksi, foreground, periodik | SELESAI (2026-11-09) | check_all hijau; scheduler 2 dtk/15 mnt, gate tertutup tanpa Auth, lastSyncedAt persisten, monitor koneksi nyata di main; workmanager ditunda ke B3. Lihat docs/progress/b2d.md |
| B3a | B3a-auth-fondasi.md | Fondasi Auth nyata: konfigurasi, sesi aman, gateway Supabase, deep link | SELESAI (2026-11-09) | check_all hijau (960 tes), 17 tes Auth lulus; `flutter_secure_storage` + `google_sign_in`; tanpa konfigurasi tetap dummy. Cloud belum punya migrasi, akun uji, dan Google Web Client ID. Lihat docs/progress/b3a.md |
| B3b | B3b-konfirmasi-pemulihan.md | Konfirmasi email nyata, penyegaran via deep link, layar password baru | BELUM | Dikerjakan setelah B3c (prioritas pengguna: sinkron); butuh akun uji/peti surat untuk verifikasi manual |
| B3c | B3c-hapus-akun-sinkron.md | Hapus akun lewat Edge, gerbang SyncCoordinator, devices, workmanager | SELESAI (2026-11-09) | check_all hijau (965 tes); gerbang sinkron + devices + hapus akun nyata; `workmanager 0.10.10` terpasang tetapi belum diuji di perangkat, iOS belum. Lihat docs/progress/b3c.md |
| B7a | B7a-audit-skema-ai.md | AI WhatsApp: audit dan rancangan skema (dokumen saja) | SELESAI (2026-11-18) | GATE: setujui docs/plans/B7a-skema.md dan jawab pertanyaan a-e di docs/progress/b7a.md; B7b belum ditulis |
| B7b | B7b-migrasi-lokal-ai.md | AI WhatsApp: migrasi lokal (dua tabel, RLS, 4 RPC, pgTAP) | SELESAI (2026-11-18) | supabase test db 306 tes PASS; terpasang di cloud laurumdb (terverifikasi dump skema); lihat docs/progress/b7b.md |
| B7c | B7c-aplikasi-ai.md | AI WhatsApp: Drift v6, repository usulan, sinkron push/pull | SELESAI; GATE LULUS (2026-11-20) | Pengguna mengonfirmasi sinkron dan usulan menjadi antrean berhasil; lihat docs/progress/b7c.md |
| B7d | B7d-percakapan.md (docs/plans) | Konteks percakapan, satu usulan per nomor, penarikan, penerimaan offline, berat eksplisit | MIGRASI CLOUD SELESAI; GATE ADOPSI MENUNGGU (2026-11-20) | Dua migrasi B7d telah diterapkan ke laurumdb. SQL 405, worker 41/41, n8n lokal 19 fixture/16 LLM nyata, check_all 1407/4 hijau. Terbitkan workflow `ai-whatsapp-weight`, lalu uji chat nyata. B7e belum dimulai |
| B7e | (docs/plans/B7-ai-integrasi.md) | AI WhatsApp: Edge Function `wa-connect` dan `wa-status` | SELESAI (2026-11-21) | Fungsi ACTIVE di cloud; 17/17 handler. Lihat docs/progress/b7e.md |
| B7f | (docs/plans/B7-ai-integrasi.md) | AI WhatsApp: layar Hubungkan WhatsApp (QR \| kode pasangan) + `wa-disconnect` | SELESAI; GATE DEPLOY MENUNGGU (2026-11-23) | 21/21 handler, pgTAP 405/405, check_arch OK; check_all terblokir SDK 3.50.1 (lihat STATE.md). Lihat docs/progress/b7f.md |
| B7g-B7h | (belum ditulis) | AI WhatsApp: penyetelan, uji | MENUNGGU | Mulai setelah GATE B7f; lihat docs/plans/B7-ai-integrasi.md |
| B5, B6, B8 | (belum ditulis) | Printer nyata, Play Store, Pro | MENUNGGU | Lihat docs/backend/ROADMAP.md |

Setelah No 21 selesai, kerjakan backend: BP0, lalu B1a-B1f (B0 setelah B1f, karena hasil B1 langsung terlihat di HP), rencana di docs/backend/ROADMAP.md. Baris berstatus MENUNGGU belum punya prompt dan jangan diambil; minta penyusunannya setelah B1f SELESAI.

Catatan 4 Nov 2026: docs/backend/ROADMAP.md sudah tersedia dan dibaca; urutan lokal dahulu tetap berlaku.

Catatan 9 Nov 2026: B3c dikerjakan sebelum B3b atas permintaan pengguna (prioritas
sinkron); gerbang sinkron hanya bergantung pada sesi B3a. Migrasi cloud sudah
diterapkan pemilik, jadi B3c tidak lagi memblokir. B3b tetap BELUM.
