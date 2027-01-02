# Arsitektur kandidat · Tahap 03

**Batas keputusan.** [PRD Tahap 04](PRD.md) menetapkan remote desktop native. Stack kandidat LAN disetujui pada Tahap 03. PoC membatasi capture dan input pada jendela serta penghitung dummy. Full display, input sistem, trust persisten dan reconnect masih dirancang.

## Jalur yang ada di source

```mermaid
flowchart LR
  person["Pemilik Mac"] -->|Start| host["Host · status dan Stop"]
  host --> cap["ScreenCaptureKit · filter window milik proses"]
  cap --> enc["VideoToolbox H.264 · 1 in flight"]
  enc --> local["AVSampleBufferDisplayLayer Mac"]
  enc -->|AVCC| link["NWConnection TLS-PSK · Wi-Fi local link"]
  link --> render["AVSampleBufferDisplayLayer iPhone"]
  iphone["Scan QR · konfirmasi kode"] --> link
  link -->|Tap dummy saja| gate["Host · izin kontrol dan freshness"]
  gate --> fixture["Counter lokal"]
  fixture --> cap
  host -->|Approve atau revoke| gate
```

Capture.swift memilih tepat satu window ID milik PID saat ini, tanpa audio atau kursor. Filter tidak diperluas jika target hilang. Sumber dummy bergerak agar SCStream memberikan frame. Ukuran output 1920×1080, NV12 video-range, interval minimum 1/30 s, queueDepth 3. Jumlah callback aktual dapat berbeda. VTCompressionSession diatur realtime, tanpa reordering, target 12 Mbps, setiap frame keyframe. Decoder sistem menerima SPS/PPS dan NAL AVCC melalui sample buffer dengan DisplayImmediately. Hardware acceleration harus dibuktikan terpisah.

Satu encode dan satu pengiriman frame aktif. Saat sibuk, lewati frame baru. Buffer output decoder yang penuh menyebabkan skip. Penghitung queued menunjukkan enqueue, bukan presentasi akhir. Kernel TCP masih bisa menyimpan backlog. All-intra mempermudah pemulihan tanpa dependensi frame, dengan biaya bitrate. Callback ScreenCaptureKit, state koneksi, enqueue dan UI berbagi main queue. Encode, pengosongan buffer per frame dan invalidasi encoder berjalan di queue serial tersendiri. Pengosongan ini mengatasi timeout saat hanya ada satu frame aktif dalam uji Intel. Ukur dampak energi dan throughput aktual dengan Instruments. Tidak ada klaim realtime deterministik.

## Rancangan setelah gate, belum diimplementasikan

```mermaid
flowchart TD
  mobile["Devices · Remote viewer · Settings"] --> lifecycle["Session coordinator"]
  lifecycle --> trust["Identitas perangkat · Keychain dan daftar cabut"]
  lifecycle --> media["Kanal media · frame dan keyframe"]
  lifecycle --> input["Kanal input · epoch display dan lease"]
  lifecycle --> control["Kanal kontrol · capabilities dan lifecycle"]
  control --> auth["Kebijakan host · izin capture dan input"]
  input --> auth
  auth --> apps["Interaksi desktop melalui UI Mac"]
```

Pisahkan model bersama dari framework. DeviceRef, SessionRef dan DisplayRef memakai ID opaque lokal. Simpan identitas perangkat persisten non-synchronizing di Keychain hanya setelah audit skema trust. Stop menutup seluruh kanal dan lease. Revoke menandai trust dicabut sebelum memutus koneksi. Disable Control melepas input tertahan dan menaikkan epoch. Tidak ada input lintas epoch. Koneksi baru selalu view-only.

Transport kandidat memiliki kanal input yang independen dari antrian video. PoC hanya memisahkan tipe pesan dan arah data pada satu koneksi TCP. HOL blocking masih mungkin. Untuk QUIC, pertimbangkan stream terpisah lalu ukur loss dan fairness. Jangan memecah koneksi tanpa binding ke identitas serta sesi yang sama. Tidak ada implementasi QUIC saat ini.

Kebijakan host memeriksa versi, identitas peer, scope capture dan izin kontrol. Ketika izin tidak tersedia, tampilkan penyebab dan cara pulih. Jangan mengeksekusi perintah shell melalui kanal remote.

## Adaptasi video yang perlu diuji

Kumpulkan per detik waktu capture, encode, queue, bytes, drop, decoded dan presented. Jika sender queue menumpuk atau frame melewati batas umur, turunkan bitrate terlebih dahulu lalu resolusi atau FPS. Naikkan perlahan setelah stabil. Histeresis, batas bitrate dan GOP diuji pada workload teks dan gerakan. Bandingkan legibility, energi dan recovery sesudah IDR. Jangan kirim delta setelah referensi hilang. 60 FPS menunggu baseline 30 FPS.

## Kompatibilitas

Target eksperimental macOS 14 dan iOS 17, Swift language mode 5. Target uji belum menentukan minimum produk. Cek versi Xcode yang mendukung OS host dan versi iOS aktual serta SDK terpasang. MacLab memakai SwiftUI untuk status dan AppKit untuk window dummy. PhoneLab memakai SwiftUI dan UIKit/VisionKit untuk QR. UX khusus iPad, hardware keyboard, gesture umum, Accessibility input dan hotplug display di luar PoC. Bukti perangkat nyata tersedia di laporan PoC. Minimum OS produk masih terbuka. Lihat [ADR](ADR/README.md).
