# Reproduksi pada perangkat yang diizinkan

Mulai hanya dengan akun pengujian dan data dummy. Jangan mengirim serial number, akun, SSID, alamat jaringan, invite atau transcript. Tidak ada kebutuhan instalasi library tambahan. Jika tool tidak ada, laporkan BLOCKED dan minta ACC sebelum instalasi.

## 1. Preflight

[Pemeriksaan otomatis dan lembar uji perangkat](PHYSICAL.md) tersedia untuk versi lokal. Jika memakai ZIP tanpa .git, lewati tiga perintah Git berikut.

```sh
git status -sb
git branch -avv
git rev-parse --short HEAD
sw_vers -productVersion
sysctl -n machdep.cpu.brand_string
xcodebuild -version
xcodebuild -showsdks
xcode-select -p
xcodebuild -list -project apple/RemoteLab.xcodeproj
```

Catat model dan versi iOS dari Settings → General → About. Cocokkan dengan [Xcode](https://developer.apple.com/xcode/system-requirements). Pastikan host mendukung Xcode dan deployment target eksperimen. Jika target lebih baru dari perangkat, hentikan dan kaji ulang. Jangan memperbarui OS atau membeli membership tanpa persetujuan.

## 2. Build check dan run lokal

```sh
xcodebuild -project apple/RemoteLab.xcodeproj -target MacLab -configuration Debug -sdk macosx CODE_SIGNING_ALLOWED=NO build
xcodebuild -project apple/RemoteLab.xcodeproj -target PhoneLab -configuration Debug -sdk iphoneos CODE_SIGNING_ALLOWED=NO build
open apple/RemoteLab.xcodeproj
```

Perintah tanpa signing hanya memeriksa compile/link. Untuk Run pilih konfigurasi development dan signing yang sudah tersedia di Xcode. Pilih Team sendiri dan bundle ID unik untuk PhoneLab pada checkout lokal. Jangan commit Team ID, provisioning profile atau penggantian bundle lokal. Jangan lanjutkan bila Xcode menawarkan enrollment berbayar. Simulator tidak menggantikan uji fisik scanner, network, latency atau energi.

1. Jalankan MacLab di My Mac. Pastikan status Stopped. Pilih Capture my dummy window. Izinkan Screen Recording lewat Settings jika OS meminta, relaunch jika diperlukan. Jika ditolak atau frame pertama gagal, jangan memperluas pilihan window.
2. Pastikan preview hanya menampilkan angka, jam dan progress pada window dummy. Bandingkan jam dan warna. Pastikan tidak ada desktop, QR atau window lain ikut tampil. Tekan Stop dan pastikan preview bersih. Ulang tiga kali sebelum menguji LAN.
3. Hubungkan iPhone dan Mac ke Wi-Fi privat yang sama, tanpa mengubah firewall atau router. Jalankan PhoneLab pada iPhone. Aktifkan preview Mac, pilih Invite one iPhone on Wi-Fi. Jangan merekam area QR. Pilih Scan private invite di iPhone, izinkan kamera dan Local Network ketika diminta. Matikan screen sharing pihak lain.
4. Sebelum konfirmasi, iPhone tidak boleh melihat frame. Cocokkan enam digit di kedua perangkat. Jika berbeda atau ada peer tak dikenal, Stop Sharing. Jika sesuai, klik Codes match. Pastikan iPhone hanya melihat dummy dan view-only. Jika TLS gagal, catat kategori kegagalan dan versi, tanpa melemahkan TLS.
5. Hanya dengan izin pemilik, klik Permit dummy counter only di Mac. Aktifkan Enable dummy control di iPhone. Satu tap Increment harus mengubah penghitung sekali. Tanpa salah satu izin tidak ada perubahan. Jangan memberi izin Accessibility atau menjalankan input umum. Tidak ada jalur tersebut di lab.
6. Uji Revoke control, Stop Sharing, tutup window, dan iPhone background secara terpisah. Pastikan tidak ada increment berikutnya atau akses otomatis. Ukur waktu penghentian lokal serta waktu pembersihan tampilan ponsel secara terpisah. Buat QR baru setiap percobaan. PoC belum mendukung reconnect persisten.

## 3. Uji negatif dan pengukuran

- Uji undangan kedaluwarsa setelah 60 s, kode yang tidak cocok dengan sengaja ditolak pemilik, pembatalan pairing dan Wi-Fi terputus pada perangkat uji yang diizinkan. Terapkan [kriteria stop](../SECURITY.md). Uji malformed data hanya pada parser fixture offline.
- LAN baseline: catat CPU/chip, RAM, versi aplikasi, SDK, OS, ukuran, refresh, kondisi daya/thermal, jenis akses poin, band dan jarak. Kondisi jaringan dilaporkan tanpa identitas. Warm-up 30 detik, 3 × 120 detik untuk preview lalu LAN, ulang profil motion yang sama. Target 1080p30. Laporkan frame lengkap SC, skip encoder, drop saat send, bytes ES dan wire, enqueued serta presented secara terpisah. Counter UI adalah sampel, gunakan Instruments dan observasi display untuk memvalidasi presentasi.
- Latency: gunakan kamera eksternal yang sudah tersedia dengan izin, idealnya 120/240 fps. Rekam hanya jari dan layar penghitung di iPhone sesudah QR ditutup. Sampel ≥100 tap per run, tiga run, jeda ≥1 s. Delta frame dari kontak pertama sampai warna/angka berubah pada iPhone ×1000/fps kamera. Laporkan jumlah gagal, median, p95 nearest-rank dan ketidakpastian resolusi kamera. Jangan menghapus timeout dari laporan. Target p95 <150 ms pada tiap run LAN baik. Tanpa kamera, gunakan instrumentasi tambahan dan laporkan latency internal secara terpisah, tanpa klaim input-to-photon.
- Instruments: Time Profiler CPU, Allocations/VM Tracker untuk memori termasuk buffer, Core Animation atau Metal System Trace bila tersedia, Energy Log/Power Profiler sesuai versi, Network untuk bytes. Bandingkan idle, capture saja, LAN, LAN + input. Laporkan tool yang tidak tersedia. Tidak membeli alat uji.
- Waktu pulih: 30 interrupt terkontrol setelah ada mode reconnect aman. Saat ini ukur waktu pairing ulang secara terpisah. Jangan menganggapnya hasil reconnect PRD. Reliability 40 sesi ×30 menit serta 60 FPS bersifat lanjutan setelah baseline lolos.
- Sleep, lock, closed lid, VPN dan mode koneksi Tailscale memerlukan izin pemilik dan desain transport yang sesuai. Jangan mengubah sleep policy. Pada PoC Wi-Fi local-only, catat VPN sebagai NOT TESTED. Jangan gunakan fitur login, wake atau unlock otomatis.

## 4. Jalankan ulang pemeriksaan portabel jika tool sudah tersedia

```sh
python3 tools/check_lab.py
python3 tools/test_fixtures.py
python3 tools/probe.py
python3 tools/media.py
```

Probe hanya untuk Codex CLI lokal, HOME sementara, tanpa inference. Benchmark media memerlukan FFmpeg dengan libx264. Script menggunakan satuan peak RSS KiB Linux. Jangan menyalin label unit tersebut ke macOS tanpa konversi.

## 5. Format hasil per run

```text
build | OS/SDK | device class | network class | run | seconds
captured | encoded | sent | enqueued | presented | drops by stage
tap total | unconfirmed | median ms | p95 ms | camera fps
CPU | GPU | peak RAM | energy | ES Mbps | wire Mbps
Stop host ms | clear client ms | repair ms | reconnect ms
result | sanitized error | tool limitations
```

Simpan hanya agregat yang disanitasi. Jangan commit trace, video, transcript, screenshot atau data jaringan mentah.

## 6. Uji lanjutan tanpa perangkat fisik

**macOS** — setelah preflight serta build unsigned di atas, jalankan berikut di root repo.

```sh
bash tools/apple-smoke.sh
```

Script mengompilasi biner sementara dengan LAB_TEST. Biner tidak masuk ke aplikasi. Menggunakan encoder, pembungkus AVCC, pemeriksaan TLS dan kebijakan Host dari source aplikasi. Input berupa piksel NV12 sintetis. Pengujian mengikat listener pada loopback IPv4 saja tanpa discovery. Tidak ada pengambilan layar atau akses kamera. Sebagian kasus memakai peer Link sintetis. Dua kasus lain menjalankan model Phone yang sama pada macOS untuk memeriksa pembatalan dan video macet. Aktivasi UI, izin iOS dan pemindaian kamera belum tercakup.

**Referensi Linux** — dengan Python 3.13 yang memiliki ssl.HAS_PSK dan FFmpeg libx264.

```sh
python3.13 tools/test_wire_reference.py
```

Uji referensi terpisah memakai socketpair Unix lokal, OpenSSL, PSK sementara dan 30 frame 1080p. Dalam mode PSK murni ini autentikasi memakai secret acak dan satu cipher yang diizinkan, tanpa sertifikat. Jangan mengubahnya menjadi koneksi IP. Pembanding piksel FFmpeg hanya memeriksa keutuhan hasil decode. Catat sebagai hasil referensi, bukan pengujian platform Apple.

Probe Codex yang diperluas membuat satu thread ephemeral read-only pada HOME sementara dan mengecek ID serta status idle. Tidak memulai turn atau membuat permintaan inferensi.

## 7. GitHub Actions standar

[Workflow](../../.github/workflows/apple-validation.yml) pada cabang poc/phase-03 menjalankan build macosx dan iphoneos tanpa signing serta uji native pada push yang mengubah apple/ atau tools/apple*. Simulator hanya dipicu manual. Log publik harus bebas data pengguna. Jangan masukkan token atau signing di job ini.

Perintah yang dipakai untuk pengujian manual pada runner sementara GitHub Hosted dengan ACC pemilik tercantum di bawah. Pilih satu per kebutuhan. Dua opsi pertama hanya memicu simulator iOS 18. Opsi terakhir menjalankan build, uji native dan simulator iOS 26.

```sh
gh workflow run apple-validation.yml -r poc/phase-03 -f platform=simulator-15-intel
gh workflow run apple-validation.yml -r poc/phase-03 -f platform=simulator-15
gh workflow run apple-validation.yml -r poc/phase-03 -f platform=macos-26-intel
```

Script memilih simulator shutdown pada runner sementara, boot, install hasil build iphonesimulator, launch dan cek PID sesudah lima detik, lalu mencoba shutdown. Build berhasil saja belum membuktikan aplikasi terbuka. Simpan hasil terpisah untuk tiap keluarga perangkat dan versi runtime. Jangan memakai script ini pada simulator pribadi.
