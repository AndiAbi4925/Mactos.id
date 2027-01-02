# Architecture Decision Records · 2027-01-01

Pada 2027-01-02 UTC, pemilik menerima Tahap 03 dengan batas bukti. Swift dan SwiftUI, ScreenCaptureKit, VideoToolbox H.264 dan Network.framework dengan Bonjour disetujui sebagai **stack kandidat prototipe LAN**. Status ini mencakup ruang lingkup PoC pada ADR-01 sampai ADR-03 serta discovery LAN pada ADR-05. Pilihan trust persisten, transport produksi, jalur VPN, distribusi dan integrasi agent tetap PROPOSED. Lihat [penerimaan Tahap 03](../qa/POC-REPORT.md).

## ADR-01 · Apple native

Pilih Swift dan SwiftUI untuk shell, AppKit untuk identitas window, UIKit/VisionKit untuk scanner dan surface. SwiftUI saja lebih kecil tetapi kontrol lifecycle window dan render layer perlu bridge. Target eksperimen macOS 14 / iOS 17 memberi baseline modern, sementara menurunkan minimum memperluas jangkauan dan matriks QA. Cek perangkat dan compiler dahulu. PoC serialisasi status pada main queue. Mitigasi jitter dengan memisahkan pekerjaan berat ke worker terbatas setelah profiling. Jangan memindahkan sample buffer lintas actor tanpa model ownership.

## ADR-02 · Capture dan media

ScreenCaptureKit memungkinkan filter satu window. Dibandingkan screen penuh, risiko data lain ikut tampil lebih rendah. Pilih VT H.264 all-intra dan AVSampleBufferDisplayLayer untuk eksperimen. All-intra lebih mahal pada bitrate. Uji GOP pendek, keyframe recovery dan encoder low latency sesudah baseline. VTDecompressionSession dengan renderer Metal memberi kontrol timestamp dan color lebih baik namun menambah code path dan ownership pixel buffer. HEVC berpotensi mengurangi byte pada kualitas serupa, perlu cek hardware decode dan lisensi codec serta energi. Tidak ada kesimpulan biaya royalti. Hindari memasukkan x264 atau FFmpeg ke aplikasi.

## ADR-03 · Transport

| Alternatif | Nilai | Biaya dan syarat |
|---|---|---|
| TCP + TLS via Network.framework | Sederhana, andal, API bawaan | Retransmit dan head-of-line. Batasi queue dan ukur latency. |
| QUIC melalui Network.framework | Stream independen, TLS terintegrasi | Pengujian loss, datagram availability dan kompatibilitas jaringan. |
| WebRTC | Media adaptation, congestion control, ICE dan DTLS-SRTP | Dependency, signaling, patch, lisensi, potensi relay dan biaya. |

PoC memakai TCP + TLS. TLS merupakan proteksi, bukan pengganti TCP atau QUIC. Evaluasi QUIC jika p95 memburuk saat loss. WebRTC memerlukan ACC dependency. Target produk memisahkan input dari frame dan memberi prioritas pada Stop, revoke serta cancel. Tidak ada jalur plaintext.

## ADR-04 · Pairing dan trust

Lab menggunakan PSK acak 256 bit temporer per QR, persetujuan lokal dan pembatasan satu sesi. Mudah dihapus dan tidak bergantung CA pihak ketiga. Kelemahan utama meliputi QR sebagai bearer secret, suite lama tanpa forward secrecy, tidak adanya identitas lintas sesi dan kewajiban scan ulang. Jangan kunci mekanisme ini untuk MVP. Kandidat selanjutnya TLS modern dengan autentikasi dua pihak dan identitas perangkat di Keychain, memakai library platform dan verifikasi standar. Bandingkan provisioning, rotasi, pemulihan serta revoke saat offline. Perlu ACC dan review terpisah.

## ADR-05 · Discovery dan akses privat

Bonjour hanya untuk menemukan layanan lokal. Wi-Fi local-only pada PoC sengaja mengecualikan jalur VPN routed. Untuk MVP, evaluasi endpoint privat manual atau MagicDNS dengan verifikasi peer yang sama. Tailscale menyediakan jalur direct, peer relay dan DERP. Ukur tiap jalur terpisah karena RTT berbeda. Personal nonkomersial memiliki batas plan. Aplikasi tidak mengonfigurasi router, relay atau VPN. Jangan melonggarkan listener PoC untuk menguji internet.

## ADR-06 · Integrasi agent

Pilih registry lokal dengan capability per sesi dan skema event internal kecil. Adapter resmi memudahkan status terverifikasi tetapi membutuhkan pemeliharaan versi, consent dan pemeriksaan terms. Remote manual tetap tersedia bila capability hilang. Menjalankan SDK sendiri berpotensi menimbulkan biaya dan sesi baru. Tidak diaktifkan. Belum ada ACC menjadikan SDK atau subscription tertentu wajib.
