# Project state · 2027-01-02 UTC

Phase 03 was accepted with its documented prototype limits. **Phase 04 now covers native remote desktop only.** See the [PRD](docs/PRD.md) and [roadmap](docs/ROADMAP.md) for the active scope. Notes under Riwayat describe prior milestones.

## Active checkpoint · design/phase-04

Scope and research checkpoint `eb8709c` builds on design baseline `d737eb7`. The [visual review](docs/design/PHASE-04-REVIEW.md) records Figma pages 00–04, three direction boards with 30 light/dark frames, a core wireframe and a drop-off for the owner's vectors. Page 15 preserves earlier work. See `git log -1` for the review checkpoint SHA.

Direction selection is pending. Relay Ink is recommended. Phase 04 brand, foundations, reusable components, detailed screens, clickable prototype and reviews follow the direction gate. The design branch contains documentation revisions. Phase 03 evidence and code remain available on `poc/phase-03`. A new native build and accessibility or device QA were not run for this checkpoint.

## Riwayat

Repo awal kosong, tanpa base branch. Pengujian lanjutan berlangsung di test/phase-03-validation dari 6a83b01, dipush ke poc/phase-03 sesuai ACC pemilik.

- 069f8a1, 5a2b9cb, f20ca4b — lab, target Xcode, arsitektur, threat model dan ADR.
- 418889b, 65369ef, 1a0e6ad — referensi TLS/media, probe tiga CLI dan bukti akses tanpa login.
- cb8c16c, c2bd7ab, a837d39 — kompatibilitas SDK, encode satu frame dan penutupan saat TLS ditolak.
- 5a8fc8e, 4663a7d — uji model Phone lewat loopback serta opsi simulator. Revisi sumber untuk verifikasi akhir 4663a7d. Gunakan git log -1 untuk checkpoint dokumentasi terbaru.

## Status

Lihat [hasil dan run CI](docs/qa/POC-REPORT.md), [bukti CLI](docs/research/AGENT-FEASIBILITY.md) serta [handoff](HANDOFF.md). [CI 4663a7d](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180706989) meloloskan build unsigned MacLab dan PhoneLab pada Xcode 26.6. Delapan uji native macOS Intel, lima uji referensi protokol dan lima uji fixture agent lulus. PhoneLab lolos peluncuran pada empat kombinasi simulator Intel dan satu simulator iPhone arm64. Job iPad arm64 dibatalkan saat mengantre. Ketiga CLI memberikan sinyal nyata terbatas tanpa login. Belum ada validasi capture melalui izin OS atau stream fisik, pengukuran performa LAN maupun approval agent. Semua data perangkat pengguna tetap di luar repo.

## Checkpoint lokal dari 2c157df · 2027-01-01 UTC

Branch test/phase-03-device-checks. 93b0f25 memeriksa event Codex, 173bed3 menambah preflight dan analisis tap, 42633b0 memverifikasi hook Claude dan 0992bb9 memisahkan respons ACP. Kode aplikasi tidak berubah. Alat bantu lulus 9 uji sintetis dan fixture provider lulus 7 uji. [Panduan fisik](docs/qa/PHYSICAL.md) dan [bukti provider](docs/research/AGENT-FEASIBILITY.md) tersedia lokal. Cloud ini tidak terhubung ke perangkat. Validasi fisik, tindakan agent dan gate tetap terbuka. Tidak ada push lanjutan.

### Pembaruan operator · 2027-01-01 UTC

Bukti Terminal dari Mac pemilik menunjukkan 8/8 uji native sintetis lulus. Preflight lewat ZIP terblokir lokasi folder. Pemeriksa mandiri 0d686e9 menerima --project untuk checkout 2c157df dan lulus 11/11 kasus sintetis. Dua build aplikasi lokal, perangkat iOS dan LAN masih menunggu bukti. Kode Swift tetap sama. Branch lokal test/phase-03-device-checks belum dipush.

### Peluncuran lokal · 2027-01-01 UTC

MacLab berjalan di My Mac pada M4 arm64, status awal Stopped. Uji capture dan iPhone tetap terbuka. Preflight CLI terhenti di xcodebuild -version, lalu pada percobaan lain karena direktori kerja salah. Periksa [bukti kedua](docs/qa/POC-REPORT.md). Tidak ada push atau perubahan aplikasi.

### Hasil perangkat terbaru · 2027-01-01 UTC

Branch lokal test/phase-03-capture dari 3554d93. Xcode 27.3, SDK 27.3, iPhone fisik, build unsigned dua target serta 8/8 uji sintetis terkonfirmasi sebelum patch. Preview gagal saat startup dengan pesan generik. 415add1 memisahkan diagnosis dan membatasi penemuan jendela pada macOS 14.4+. Perlu uji ulang di Mac sebelum LAN. Tidak ada push atau perubahan fase.

### Startup capture berhasil · 2027-01-01 UTC

Cabang lokal test/phase-03-capture, kode 415add1. Bukti operator menunjukkan preview mulai menerima frame dan 8/8 smoke lulus. Perlu mengonfirmasi tampilan utuh serta tiga siklus Stop sebelum pairing. Pengujian iPhone fisik, performa LAN, integrasi agent dan keputusan stack masih terbuka. Hanya pembaruan dokumen, tanpa push.

### Preview utuh · 2027-01-01 UTC

Satu pengamatan menunjukkan isi dummy di preview lokal dan 4.107 enqueue dari 4.108 frame masuk dengan satu skip encoder. Periksa gerakan dan tiga siklus Stop, lalu jalankan PhoneLab pada iPhone fisik. Pengamatan tampilan, batas metrik dan status LAN ada di [laporan](docs/qa/POC-REPORT.md). Cabang test/phase-03-capture, kode tetap 415add1.

### Sesi pertama pada iPhone fisik · 2027-01-01 UTC

Pairing dan tampilan view-only awal PASS pada bukti operator. PhoneLab menunjukkan 204 queued pada 29,4 fps. Satu tap kontrol dummy juga PASS menurut operator, penghitung menjadi 1. Pencabutan dan Stop, kestabilan LAN dan latency tetap terbuka. [Laporan](docs/qa/POC-REPORT.md) mencatat batas pengukuran. Cabang lokal test/phase-03-capture.

### Sampel Wi-Fi dua menit · 2027-01-02 UTC

PhoneLab menunjukkan 29,4 fps pada akhir uji menurut operator. Stop Sharing dari Mac PASS menurut operator. PhoneLab kembali ke Scan private invite. Operator juga mengonfirmasi preview hilang setelah Revoke control and end. Uji background PASS. PhoneLab kembali ke Scan private invite setelah dibuka kembali dari Home Screen. Penutupan jendela dummy PASS. Konfirmasi freeze atau disconnect selama uji dua menit masih terbuka. Latency fisik NOT TESTED karena operator memilih melewati uji dengan satu ponsel.

### Review agent · 2027-01-02 UTC

Probe Codex tanpa login lulus lagi dan fixture provider lulus 7/7. [Review agent](docs/research/AGENT-FEASIBILITY.md) mencatat bukti Claude dan Antigravity serta kebutuhan pengujian tugas atau sesi dummy yang diotorisasi. Gate Tahap 03 masih terbuka.

### Ulasan penerimaan · 2027-01-02 UTC

Branch test/phase-03-acceptance dari 9de205d. c126906 menambahkan pemeriksaan autentikasi Codex tanpa login. [Gate terbaru](docs/qa/POC-REPORT.md) menggabungkan bukti perangkat fisik, hasil uji ulang dan keputusan yang masih terbuka. Checkpoint ini menyiapkan keputusan yang kemudian disetujui pada penutupan di bawah.

### Penutupan · 2027-01-02 UTC

ACC pemilik menutup Tahap 03 dengan batas yang dilaporkan. Stack kandidat prototipe LAN disetujui. Hasil perangkat, status 1080p30 dan latency yang belum diuji, serta batas tiga provider ada di [laporan](docs/qa/POC-REPORT.md). Checkpoint penutupan memakai branch tujuan publik poc/phase-03. Kode aplikasi yang diuji fisik berasal dari 415add1. Checkpoint CI 637766e meloloskan kedua build unsigned dan 8/8 uji native. [Run CI](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53273493978). Gunakan git log -1 untuk SHA dokumen penutupan.

## Riwayat pembukaan Tahap 04 · 2027-01-02 UTC

Pemilik memberi ACC Tahap 04. Cabang design/phase-04 dimulai dari checkpoint 665681b. [Baseline desain](docs/design/PHASE-04-BASELINE.md) mencatat navigasi yang disetujui, alur consent dan temuan uji fisik. Akses Figma terdeteksi. Brief 04_Brand_Design_System_UI_UX_Figma.md tercantum pada pesan pemilik, tetapi isinya belum tersedia pada workspace. Draf Figma untuk pairing dan kontrol sudah dibuat. Lima frame iPhone dan dua panel Mac ditinjau secara visual. Pilihan nama, sistem desain dan cakupan prototipe menunggu isi brief yang lengkap.

Arah visual Apple × Notion ditambahkan pada canvas yang sama dengan tiga studi iPhone dan satu Mac Companion. [Baseline desain](docs/design/PHASE-04-BASELINE.md) mencatat pilihan visual, pemeriksaan Figma dan kontras. Pratinjau pesan tersedia. Isi lengkap brief masih belum dapat dibaca.
