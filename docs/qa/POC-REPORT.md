# Laporan PoC · 2027-01-01 UTC

**Keputusan: gate belum lolos.** Tidak ada build Apple, hasil perangkat atau sign-off keamanan. Kode pada commit 5a2b9cb adalah eksperimen untuk direproduksi, bukan produk produksi. Tidak ada hardware, subscription atau kredit API yang dibeli.

## EXECUTED · Linux x86_64

Python 3.12.14, FFmpeg 7.1.5-0+deb13u1 dengan libx264, OpenSSL CLI 3.5.7. Tidak ada macOS SDK, Swift, Xcode, xcrun atau iPhone terkait. OpenSSL versi ini hanya inventory dan tidak memvalidasi TLS aplikasi.

### Referensi CPU sintetis

Jalankan python3 tools/media.py dari repo. Tiga putaran independen testsrc2 1920×1080 30 Hz selama 10 detik media per putaran. Encode libx264 2 threads, ultrafast, zerolatency, GOP 30, target 6 Mbps. Decode software 2 threads ke null. Perf counter mengukur dua subprocess secara berurutan termasuk startup dan transfer pipe di memori. Waktu CPU adalah delta user + system seluruh child. Max RSS merupakan high-water mark kumulatif child proses di Linux.

| Run | Decoded/target | Encode s | Decode s | Throughput fps | Rerata ms/frame | Mbps ES | CPU s | Peak KiB |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 | 300/300 | 4.006 | 1.391 | 55.59 | 17.99 | 6.147 | 9.012 | 149036 |
| 2 | 300/300 | 3.755 | 0.880 | 64.73 | 15.45 | 6.147 | 8.018 | 149036 |
| 3 | 300/300 | 2.829 | 0.998 | 78.39 | 12.76 | 6.147 | 6.841 | 149036 |

Selisih jumlah frame offline nol. Pengujian tidak mengikuti waktu nyata, tidak mengukur latency interaktif, jaringan, dropped deadlines, frame presentation, GPU atau energi Apple. Bitrate, GOP, encoder dan metode berbeda dari MacLab. Jangan gunakan angka ini untuk menyimpulkan target Apple lolos.

### Provider dan validasi

- REAL Codex CLI 0.172.0-alpha.2 app-server stdio, initialize berhasil, thread/list menghasilkan data kosong pada profil sementara yang terisolasi. Tidak ada permintaan inference, autentikasi pengguna atau pembacaan sesi nyata. CLI memberi peringatan pembuatan PATH alias sementara ditolak. Kedua respons tetap berhasil.
- MOCK lima test Python untuk tiga model event, unknown dan identitas request. PASS 5/5. Tidak menguji implementasi provider aktual.
- STATIC dua plist dan 38 referensi objek proyek, lima source Swift, pemeriksaan string untuk batas PoC. PASS. Ini tidak memvalidasi syntax Swift, linking, signing atau sandbox runtime.

## Gate

| Kriteria | Status | Bukti yang kurang |
|---|---|---|
| Izin dan distribusi | PASS dokumenter / NOT TESTED runtime | TCC, sandbox, local network, camera, signing |
| Capture → H.264 → decode lokal Apple | NOT TESTED | Build asli dan audit frame |
| TLS, invite, Stop dan revoke | NOT TESTED | Handshake cipher nyata, kasus gagal dan waktu berhenti |
| iPhone 1080p30 LAN | NOT TESTED | Frame tampil, drops, bandwidth dan kondisi Wi-Fi |
| Input dummy p95 <150 ms | NOT TESTED | Pengamatan tap sampai perubahan pada iPhone |
| Reconnect, energi, lock, sleep dan lid | NOT TESTED | Perangkat dan izin khusus |
| Tiga agent | BLOCKED | Task dan output terotorisasi, dua CLI belum tersedia, ACC blocker |
| Stack | BLOCKED | Review ADR dan ACC |

Tidak ada PASS end-to-end. Target latency khusus Tahap 03 lebih ketat dari target awal p95 ≤200 ms di PRD. Ukur keduanya pada sampel yang sama. Lihat [prosedur](REPRODUCE.md).
