# Handoff · Tahap 03

Baca AGENTS.md, PROJECT_STATE.md, DECISIONS.md, SKILLS.md dan [laporan](docs/qa/POC-REPORT.md). Dokumen lengkap 01–02 disampaikan melalui chat, tidak diimpor ke repo publik. Cabang poc/phase-03 terpisah. Jalankan git status -sb, git branch -avv dan git log -4 sebelum perubahan baru.

**Langkah persis berikutnya** pada Mac uji yang diizinkan: ikuti [preflight](docs/qa/REPRODUCE.md), periksa Xcode dan SDK, lalu build MacLab dan PhoneLab tanpa signing. Catat versi dan error yang sudah disanitasi. Lanjutkan hanya jika aman ke preview dummy lokal, pairing satu sesi di Wi-Fi dan uji kontrol counter. Tidak meminta izin Accessibility, kredensial atau pembayaran.

Pemeriksaan Linux yang dilakukan: python3 tools/check_lab.py, python3 tools/test_fixtures.py, python3 tools/probe.py, python3 tools/media.py, git diff --cached --check. Hasil dan keterbatasan ada di laporan. Tidak ada Xcode, Swift, Apple SDK, TCC, iPhone, Claude Code atau Antigravity pada lingkungan lab Linux.

Untuk chat baru: lanjutkan Tahap 03 saja dari branch ini. Jangan anggap fixture sebagai integrasi atau angka software Linux sebagai hasil Apple. Audit blocker provider bersama pemilik. Tunggu approval stack dan gate sebelum fase berikutnya.
