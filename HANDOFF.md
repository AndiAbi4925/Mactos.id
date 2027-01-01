# Handoff · Tahap 03

Baca AGENTS.md, PROJECT_STATE.md, DECISIONS.md, SKILLS.md dan [laporan](docs/qa/POC-REPORT.md). Dokumen lengkap 01–02 berada di chat, tidak diimpor ke repo publik. Audit git status -sb, git branch -avv dan git log -4. Gunakan branch uji terpisah dari poc/phase-03 dan pertahankan perubahan lokal.

## Perintah yang digunakan

- Linux — python3 tools/check_lab.py, python3 tools/test_fixtures.py, python3 tools/probe.py, python3 tools/media.py, /usr/bin/python3.13 tools/test_wire_reference.py, bash -n tools/apple-smoke.sh dan git diff --check.
- CLI terverifikasi sementara — python3 tools/agent_smoke.py claude dan python3 tools/agent_smoke.py agy, masing-masing dengan path absolut binary sebagai argumen terakhir. Binary dan profil sementara sudah dibersihkan. [Versi dan hasil](docs/research/AGENT-FEASIBILITY.md).
- GitHub Actions — [workflow](.github/workflows/apple-validation.yml) menggunakan xcodebuild unsigned, bash tools/apple-smoke.sh dan python3 -u tools/apple-simulator.py pada runner terpisah. Hasil simulator di laporan QA terpisah dari native macOS. Tidak ada signing, izin kamera, capture pengguna atau distribusi.

## Langkah berikutnya pada perangkat yang diizinkan

1. Jalankan blok [preflight](docs/qa/REPRODUCE.md) di Mac penguji. Versi macOS, Xcode, SDK, iOS dan status signing lokal belum diverifikasi. Berhenti jika Xcode atau SDK tidak kompatibel. Jangan instal atau enroll otomatis.
2. Ulang dua build unsigned, lalu bash tools/apple-smoke.sh di Mac tersebut. Bandingkan delapan hasil dengan CI. Jangan menganggap waktu sintetis sebagai kecepatan sesi.
3. Jalankan open apple/RemoteLab.xcodeproj. Dengan signing lokal yang sudah diizinkan, periksa preview Mac hanya untuk jendela dummy. Hentikan jika sumber salah, izin ditolak, atau preview macet. Lanjutkan PhoneLab pada iPhone, QR privat, cocokkan kode, view-only, izin counter, revoke dan Stop. Tidak meminta Accessibility.
4. Ikuti protokol pengukuran 3 × 120 s, minimal 100 tap per run. Laporkan hanya agregat. Jangan commit QR, alamat, rekaman layar atau transcript.
5. Review [batas tiga agent](docs/research/AGENT-FEASIBILITY.md). Login dan inferensi memerlukan persetujuan tersendiri. Jangan klaim integrasi dari fixture, daftar kosong atau fallback manual.

## Untuk chat baru

Lanjutkan Tahap 03 di AndiAbi4925/Mactos.id cabang poc/phase-03 dari HANDOFF.md. Cocokkan revisi dengan laporan QA. Prioritaskan preflight Mac dan validasi capture → preview → LAN pada perangkat yang diizinkan. Pertahankan tiga provider. Jangan kunci ADR, push perubahan baru atau mulai fase berikutnya tanpa ACC.
