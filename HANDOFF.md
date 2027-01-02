# Handoff · Tahap 04

Baca AGENTS.md, PROJECT_STATE.md, DECISIONS.md, SKILLS.md dan [laporan](docs/qa/POC-REPORT.md). Dokumen lengkap 01–02 berada di chat, tidak diimpor ke repo publik. Audit git status -sb, git branch -avv dan git log -4. Gunakan branch uji terpisah dari poc/phase-03 dan pertahankan perubahan lokal.

## Active checkpoint · design/phase-04

Use the [PRD](docs/PRD.md), [roadmap](docs/ROADMAP.md), [design baseline](docs/design/PHASE-04-BASELINE.md), [research](docs/research/PHASE-04-DESIGN.md) and [visual review](docs/design/PHASE-04-REVIEW.md). Figma pages 00–04 hold the active review. The previous boards are on 15 — Archive. Direction A is recommended and awaits the owner's selection. The owner supplies artwork in Illustration drop-off. After direction approval, review the art in both modes and develop the brand, foundations, detailed screens and interactive prototype.

Verify a fresh checkout with `git status -sb`, `git log -2 --oneline`, `git diff --check d737eb7..HEAD` and `python3 tools/check_lab.py`. Read the Figma review index for exact frame IDs. This checkpoint did not run a new Apple build or physical test.

## Tahap 03 ditutup · 2027-01-02 UTC

Pemilik menerima PoC LAN, stack kandidat dan batas bukti. [Laporan penutupan](docs/qa/POC-REPORT.md) mencatat hasil fisik, latency serta performa berkelanjutan yang belum diuji, dan blocker ketiga agent. Verifikasi target publik dengan git ls-remote origin refs/heads/poc/phase-03. Lihat [GitHub Actions](https://github.com/AndiAbi4925/Mactos.id/actions/workflows/apple-validation.yml) untuk status build pada revisi yang dipush.

ACC Tahap 04 dicatat pada checkpoint aktif di atas. Simpan commit progres yang teruji dan push ke cabang kerja GitHub yang disepakati. Pelihara batas izin distribusi dan lingkup produk di DECISIONS.md.

## Riwayat perangkat · test/phase-03-capture

Pairing fisik, tampilan view-only, satu increment, Stop Sharing dan hilangnya preview setelah revoke dikonfirmasi operator. PhoneLab juga kembali ke Scan private invite setelah operator membuka Home Screen lalu kembali. Ketika jendela dummy ditutup, operator mengonfirmasi status Dummy closed di Mac dan Scan private invite di iPhone. Operator memilih melewati pengukuran latency fisik karena hanya tersedia satu ponsel. Latency fisik NOT TESTED. Review tiga agent sudah tercatat di docs/research/AGENT-FEASIBILITY.md. Uji sesi atau tugas dummy berikutnya menunggu ACC akun dan penggunaan. Probe Codex tanpa login dan 7 fixture telah diulang. Sampel dua menit menunjukkan rata-rata enqueue 29,4 fps. Konfirmasi freeze atau disconnect selama uji sebelum mencatat status kestabilan. Lanjutkan pengukuran sesuai [protokol perangkat](docs/qa/PHYSICAL.md).

Pemeriksaan checkpoint mencakup git status -sb, git branch -avv, pencocokan label Host.swift dan Phone.swift serta git diff --check. Status tersebut mendahului ACC penutupan.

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

## Next after review

Record the selected visual direction and incorporate the owner illustrations. Finish Phase 04 deliverables before asking for Phase 05 approval. Use placeholder data for screens and keep audited PoC safeguards in place. Commit and push reviewed checkpoints to design/phase-04.
