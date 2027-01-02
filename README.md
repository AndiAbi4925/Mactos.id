# Remote Lab · Tahap 03

Eksperimen terisolasi untuk **Agent Companion + Open Remote**. Nama proyek Xcode bersifat sementara. Belum layak untuk data pribadi atau penggunaan harian.

| Komponen | Hasil |
|---|---|
| [MacLab dan PhoneLab](apple/RemoteLab.xcodeproj) | Build unsigned lolos. VideoToolbox sintetis, TLS dan izin dummy lolos di loopback macOS Intel. Uji fisik masih diperlukan. |
| [Simulator iPhone dan iPad](docs/qa/POC-REPORT.md) | PhoneLab terpasang dan diluncurkan pada runtime 18.6 dan 26.5 di Intel. Cek proses selama lima detik. |
| [Pengukuran Linux](docs/qa/POC-REPORT.md) | 3 × 300 frame sintetis. Tanpa jaringan atau layar nyata. |
| [Provider](docs/research/AGENT-FEASIBILITY.md) | Tiga CLI Linux diuji tanpa login. Codex idle dan Claude SessionStart terkonfirmasi. ACP Antigravity meminta login. Task dan approval aktual belum diuji. |
| Keputusan | Tahap 03 ditutup dengan batas bukti. [ADR](docs/ADR/README.md) mencatat stack kandidat LAN. |

### Revisi capture lokal

MacLab berhasil memulai preview pada Mac penguji setelah patch capture. Uji native lulus 8/8. Selanjutnya [periksa preview dan Stop tiga kali](docs/qa/PHYSICAL.md) sebelum pairing. Hasil CI di atas berasal dari versi sebelum patch.

### Jalur uji

Mulai dari [panduan perangkat fisik](docs/qa/PHYSICAL.md). Dari folder hasil ekstraksi, jalankan `bash tools/mac-preflight.sh --iphone --build` di Mac dengan iPhone uji terhubung. Paket ini tidak memerlukan clone ulang.

Baca [batas keamanan](docs/SECURITY.md) dan [langkah reproduksi](docs/qa/REPRODUCE.md) terlebih dahulu. Gunakan Mac dan iPhone milik sendiri pada Wi-Fi privat yang diizinkan. Jangan merekam QR. Tidak ada akun produk, credential provider, layanan publik, input sistem, akses shell atau project pengguna yang diperlukan.

```sh
open apple/RemoteLab.xcodeproj
```

Pilih MacLab untuk Mac dan PhoneLab untuk iPhone. Hanya jendela penghitung dummy yang menjadi target. Jika TLS atau izin gagal, hentikan uji. Jangan menonaktifkan verifikasi.

### Peta dokumen

- [Arsitektur](docs/ARCHITECTURE.md) · [Protokol](docs/PROTOCOL.md) · [Threat model](docs/SECURITY.md)
- [Laporan](docs/qa/POC-REPORT.md) · [Reproduksi](docs/qa/REPRODUCE.md) · [Sumber](docs/research/SOURCES.md)
- [Progres](PROJECT_STATE.md) · [Keputusan](DECISIONS.md) · [Handoff](HANDOFF.md) · [Skill](SKILLS.md)

Lisensi distribusi belum dipilih. Tidak ada izin open-source baru yang ditetapkan pada tahap ini.
