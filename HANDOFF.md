# Handoff · Tahap 03

Baca AGENTS.md, PROJECT_STATE.md, DECISIONS.md, SKILLS.md dan [laporan](docs/qa/POC-REPORT.md). Dokumen lengkap 01–02 berada di chat, tidak diimpor ke repo publik. Audit git status -sb, git branch -avv dan git log -4. Gunakan branch uji terpisah dari poc/phase-03 dan pertahankan perubahan lokal.

## Prioritas sekarang · test/phase-03-capture

MacLab mencapai Local preview dan uji native 8/8 lulus di Mac operator. Jangan menerapkan ulang patch. Isi preview sudah terlihat. Satu sampel menunjukkan 4108 frame diterima, 1 skip encoder, 4107 enqueue dan 0 skip jaringan saat preview lokal. Pastikan jam dan progress bergerak serta queued bertambah. Uji Stop Sharing / Revoke hingga status Stopped, sumber tertutup dan gambar bersih. Setelah tiga siklus sukses, jalankan PhoneLab pada iPhone fisik melalui signing development lokal yang diizinkan. Gunakan [panduan fisik](docs/qa/PHYSICAL.md) untuk uji pembatalan, view-only dan revoke di Wi-Fi privat. Hentikan jika ada akses sebelum izin. Minta hanya hasil teks tanpa QR atau kode.

Pemeriksaan lokal terakhir meliputi git status -sb, git diff --exit-code 415add1 HEAD -- apple tools/apple-smoke.swift, python3 tools/check_lab.py dan git diff --check. Bukti runtime berasal dari operator. Gate Tahap 03 tetap terbuka.

## Riwayat sebelum uji ulang

Preflight operator sudah PASS dengan DEVELOPER_DIR pada Terminal, termasuk deteksi iPhone dan dua build unsigned. Preview sebelum patch FAIL. Pada branch lokal ini 415add1 sudah termasuk. Untuk checkout lama ikuti [langkah patch dan uji ulang](docs/qa/PHYSICAL.md). Hentikan jika patch berbenturan. Jalankan bash tools/apple-smoke.sh lalu MacLab di Xcode. Laporkan hanya tahap dan kode error atau tiga hasil preview dan Stop. Jangan membuka undangan saat preview belum lolos.

Di Linux sudah dijalankan python3 tools/check_lab.py, python3 tools/test_device_lab.py, python3 tools/test_fixtures.py, bash -n tools/apple-smoke.sh dan git diff --check. git apply --check, git apply, git apply --reverse dan cmp memverifikasi isi patch serta pemulihan pada salinan 2c157df. Belum ada build baru Xcode. Tetap Tahap 03.

## Riwayat bukti kedua dari Mac pemilik

MacLab sudah berjalan pada My Mac. Langkah berikut adalah Capture my dummy window, periksa hanya jendela dummy tampil dan metrik bertambah, lalu Stop Sharing / Revoke. Ulang tiga kali sebelum LAN. Pemeriksa CLI berhenti sebelum deteksi iPhone. Jalankan dari root checkout dengan Xcode penuh. Lihat [diagnostik](docs/qa/PHYSICAL.md). Uji python3 tools/test_device_lab.py lulus 14 kasus sintetis.

## Hasil dari Mac pemilik

Delapan uji native sintetis lulus pada Mac. Lihat [laporan](docs/qa/POC-REPORT.md). File mac-preflight.sh tidak ada di checkout 2c157df. Dari root Mactos.id gunakan `xcrun python3 -I "$HOME/Downloads/device_lab.py" --project . --iphone --build` setelah menyimpan file mandiri 0d686e9. Ikuti [panduan](docs/qa/PHYSICAL.md). Catat hanya ringkasan build dan deteksi iPhone. Jangan mengasumsikan build sukses dari perintah open. Prioritaskan preview dummy lokal sebelum LAN.

## Checkpoint test/phase-03-device-checks

Basis poc/phase-03 pada 2c157df. Perubahan hanya lokal dan terdapat pada paket uji. Gunakan [panduan fisik](docs/qa/PHYSICAL.md). Perintah pertama di Mac dengan iPhone uji terhubung adalah `bash tools/mac-preflight.sh --iphone --build`. Di ZIP tidak ada metadata Git. Gunakan bundle untuk melanjutkan pekerjaan Git. Jangan kirim log mentah. Jika perangkat belum dikenali, pisahkan uji Mac dengan `bash tools/mac-preflight.sh --build`.

Pada checkpoint ini telah dijalankan git status -sb, git branch -avv, git log -4, python3 tools/check_lab.py, python3 tools/test_device_lab.py, python3 tools/test_fixtures.py, python3 tools/probe.py, kedua probe CLI sementara, bash -n tools/mac-preflight.sh, uji penolakan Linux dan git diff --check. Tidak ada build Apple baru.

## Riwayat perintah sebelumnya

- Linux — python3 tools/check_lab.py, python3 tools/test_fixtures.py, python3 tools/probe.py, python3 tools/media.py, /usr/bin/python3.13 tools/test_wire_reference.py, bash -n tools/apple-smoke.sh dan git diff --check.
- CLI terverifikasi sementara — python3 tools/agent_smoke.py claude dan python3 tools/agent_smoke.py agy, masing-masing dengan path absolut binary sebagai argumen terakhir. Binary dan profil sementara sudah dibersihkan. [Versi dan hasil](docs/research/AGENT-FEASIBILITY.md).
- GitHub Actions — [workflow](.github/workflows/apple-validation.yml) menggunakan xcodebuild unsigned, bash tools/apple-smoke.sh dan python3 -u tools/apple-simulator.py pada runner terpisah. Hasil simulator di laporan QA terpisah dari native macOS. Tidak ada signing, izin kamera, capture pengguna atau distribusi.

## Langkah berikutnya pada perangkat yang diizinkan

1. Jalankan blok [preflight](docs/qa/REPRODUCE.md) di Mac penguji. Versi macOS, Xcode dan iOS sudah dilaporkan dan cocok dengan tabel Apple. Verifikasi langsung, SDK terpilih, deteksi iPhone dan signing masih diperlukan. Berhenti jika Xcode atau SDK tidak kompatibel. Jangan instal atau enroll otomatis.
2. Ulang dua build unsigned, lalu bash tools/apple-smoke.sh di Mac tersebut. Bandingkan delapan hasil dengan CI. Jangan menganggap waktu sintetis sebagai kecepatan sesi.
3. Jalankan open apple/RemoteLab.xcodeproj. Dengan signing lokal yang sudah diizinkan, periksa preview Mac hanya untuk jendela dummy. Hentikan jika sumber salah, izin ditolak, atau preview macet. Lanjutkan PhoneLab pada iPhone, QR privat, cocokkan kode, view-only, izin counter, revoke dan Stop. Tidak meminta Accessibility.
4. Ikuti protokol pengukuran 3 × 120 s, minimal 100 tap per run. Laporkan hanya agregat. Jangan commit QR, alamat, rekaman layar atau transcript.
5. Review [batas tiga agent](docs/research/AGENT-FEASIBILITY.md). Login dan inferensi memerlukan persetujuan tersendiri. Jangan klaim integrasi dari fixture, daftar kosong atau fallback manual.

## Untuk chat baru

Lanjutkan Tahap 03 dari branch lokal test/phase-03-device-checks berbasis AndiAbi4925/Mactos.id poc/phase-03 pada 2c157df. Baca HANDOFF.md. Cocokkan revisi dengan laporan QA. Prioritaskan preflight Mac dan validasi capture → preview → LAN pada perangkat yang diizinkan. Pertahankan tiga provider. Jangan kunci ADR, push perubahan baru atau mulai fase berikutnya tanpa ACC.
