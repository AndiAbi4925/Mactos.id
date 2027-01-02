# Laporan PoC · 2027-01-01 UTC

**Tahap 03 ditutup dengan batas bukti yang disetujui pemilik pada 2027-01-02 UTC.** Penerimaan mencakup PoC LAN dan stack kandidat. Pengujian distribusi dan sign-off keamanan produksi masih terbuka.

## Ulasan penerimaan · 2027-01-02 UTC

| Kriteria | Status | Bukti atau batas |
|---|---|---|
| Build dan instalasi pengembangan | PASS | MacLab dan PhoneLab berhasil berjalan pada MacBook Pro M4 dan iPhone 17 Pro berdasarkan bukti operator. Build unsigned sebelumnya lulus pada Xcode 27.3. Distribusi dan notarization belum diuji. |
| Capture, encode, transport, decode | PASS untuk PoC fisik | Jendela dummy tampil di preview Mac dan iPhone. Pairing QR dan view-only dikonfirmasi. Uji native setelah patch capture lulus 8/8. |
| Izin dan penghentian sesi | PASS terbatas | Audit source dan izin PoC selesai. Operator mengonfirmasi satu tap dummy, Stop Sharing, revoke, background dan penutupan jendela. Penolakan input sebelum consent dan undangan kedaluwarsa lulus pada loopback. Audit distribusi, trust persisten dan pengukuran waktu penghentian masih terbuka. |
| Simulator iOS 18.6 dan 26.5 | PASS peluncuran | iPhone dan iPad virtual pada CI sebelumnya. Lihat hasil per runner di bawah. |
| 1080p30 berkelanjutan | NOT TESTED | PhoneLab menunjukkan 29,4 fps rata-rata enqueue pada akhir satu percobaan dua menit. FPS presentasi, freeze atau disconnect, CPU/GPU, RAM, bitrate LAN dan energi belum lengkap. |
| p95 input-to-display <150 ms | NOT TESTED | Operator memilih melewati uji fisik karena hanya tersedia satu ponsel. |
| Reconnect, sleep, lock, lid dan VPN | NOT TESTED | PoC mengharuskan undangan baru per sesi. |
| Kelayakan tiga provider | PASS terbatas | Codex thread ephemeral, Claude hook startup, dan Antigravity ACP initialize serta penolakan login diamati pada CLI resmi. Lihat [bukti agent](../research/AGENT-FEASIBILITY.md). |
| Sesi terotorisasi, output aktif dan approval agent | BLOCKED | Tidak ada akun uji terisolasi yang dapat dipakai dari Cloud. Pertahankan status unsupported/unavailable bila interface resmi atau akses tidak tersedia. |
| Gate Tahap 03 | ACC dengan batas | Pemilik menerima PoC, batas bukti provider dan pengukuran, serta stack kandidat LAN. Lihat [ADR](../ADR/README.md). |

### Keputusan yang diterima

Gunakan Swift dan SwiftUI dengan ScreenCaptureKit, VideoToolbox H.264, dan Network.framework dengan Bonjour untuk prototipe LAN berikutnya. Bukti fisik mendukung jalur ini untuk jendela dummy. Pertahankan pemeriksaan keamanan dan batas sesi saat ini. Keputusan trust persisten, QUIC/WebRTC, distribusi dan VPN masih membutuhkan evaluasi tersendiri.

Pertahankan Codex, Claude Code dan Antigravity dalam MVP. Perlakukan monitoring read-only sebagai sasaran pertama tiap adapter. Respons native memerlukan interface resmi terverifikasi dan consent pengguna. Laporkan keterbatasan per provider. Fallback layar manual tetap bagian dari rancangan MVP. PoC saat ini hanya menangkap jendela dummy.

Pemilik menerima PoC dengan batas tersebut. Latency dan 1080p30 berkelanjutan berstatus NOT TESTED. Approval provider berstatus BLOCKED. Keputusan stack berlaku untuk prototipe LAN.

### Ulang verifikasi untuk review

- python3 tools/check_lab.py. PASS struktur Xcode dan plist.
- python3 tools/test_device_lab.py. PASS 14/14 dengan fixture.
- python3 tools/test_fixtures.py. PASS 7/7 dengan fixture.
- python3 tools/probe.py. PASS Codex app-server ephemeral dan account/read signed-out tanpa refresh token. Tidak ada turn.
- /usr/bin/python3.13 tools/test_wire_reference.py. Percobaan sandbox tertahan pada getsockopt. Ulang dengan izin untuk Unix socket pair lokal, PASS 5/5. Tidak membuka listener publik.
- bash -n tools/apple-smoke.sh dan git diff --check. PASS.
- Build, motion dan penghentian sesi pada perangkat berasal dari pengujian operator sebelumnya. Tidak ada pengukuran fisik baru pada review ini.
- [CI penutupan pada 637766e](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53273493978). PASS kedua build unsigned dan 8/8 uji native macOS. Simulator tidak dipicu pada run ini. Kode aplikasi dan uji pada checkpoint dokumentasi berikutnya identik dengan revisi CI tersebut.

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

### Pemeriksaan lanjutan

Validasi statis dua plist, 38 objek proyek dan lima file Swift lolos. Codex memberi peringatan pembuatan alias PATH sementara ditolak. Respons yang diperiksa tetap berhasil.

| Kasus | Hasil dan batas |
|---|---|
| Referensi independen v1 | PASS 5/5. Python 3.13 ssl.HAS_PSK, OpenSSL 3.5.7 dari modul ssl, AF_UNIX socketpair. TLS 1.2 PSK-AES128-GCM-SHA256. Kunci salah ditolak. Fragmentasi hello, disconnect di tengah payload, header salah arah, batas byte, sequence dan ukuran NAL diuji. Tanpa akses LAN. |
| Integritas video | PASS. Satu uji di atas memakai testsrc2 1920×1080, 30 frame, 30 Hz, libx264 all-intra target 12 Mbps. SPS/PPS dan IDR dibungkus v1, dikirim lewat TLS, direkonstruksi dan didekode. Seluruh 30 checksum frame hasil decode sama dengan referensi sebelum transfer. Tidak mengukur throughput atau latency. |
| Fixture provider | PASS 5/5. Pemeriksaan semantik sintetis. |
| Codex | PASS sesi sementara idle, cek identitas dan penolakan ID yang tidak ditemukan. |
| Claude Code | PASS kondisi tanpa login dan pencarian scoped kosong. |
| Antigravity | PASS daftar lokal kosong, ACP initialize. Penolakan session/list tanpa login terkonfirmasi. Akses terautentikasi tidak diuji. |

Percobaan TLS awal terblokir getsockopt di sandbox. Percobaan berikutnya menemukan BrokenPipeError saat peer ditutup sebelum payload. Uji sekarang menerima putus koneksi eksplisit maupun EOF dan tetap gagal bila menerima payload. Probe agy pertama terhalang listener loopback. Detail di [laporan agent](../research/AGENT-FEASIBILITY.md). Tidak ada sesi lama, tindakan agent atau inferensi berbayar.

### CI Apple · riwayat pengujian

- [Percobaan awal Intel](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53169481736) meloloskan PhoneLab dalam tahap kompilasi. MacLab gagal karena perbedaan lebar SSLCipherSuite dengan rawValue API. Penyesuaian tipe eksplisit tanpa penggantian cipher.
- [Build setelah perbaikan](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53169961394) berhasil untuk kedua target unsigned. Uji QR dan integer berhasil, encoder dan jaringan timeout dalam harness sinkron. Beralih ke await, instrumentasi state dan pembatasan frame delay. Percobaan ini tidak dihitung sebagai kelulusan runtime.
- Dua antrean awal macOS Arm berhenti saat revisi lebih baru dikirim. Tidak ada hasil M-series dari antrean tersebut.
- [Encoder setelah perbaikan](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53179740192) mengosongkan satu frame di queue serial terpisah. Uji jaringan selanjutnya menunggu listener siap pada port loopback yang ditentukan.
- [Uji kunci salah](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180021757) mendeteksi error TLS tetapi menunggu melewati batas enam detik. Setelah penanganan waiting diperbaiki, [job native a837d39](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180398387/job/164682572720) lulus 6/6 termasuk verifikasi error TLS dan penutupan. Build lain dalam run tersebut disusul revisi baru.
- [Simulator iOS 26.5](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53179098391) pada 19e9250, iPhone 17 Pro dan iPad Pro 13-inch (M5) virtual. Build simulator PASS pada kedua job. Keduanya FAIL pada batas waktu install 90 detik sebelum launch. Tidak ada bukti crash aplikasi dari timeout ini.
- [Simulator iOS 18.6 Intel](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180034271) pada 24b5382. Kedua log menunjukkan timeout install setelah 90 detik. GitHub menandai job iPad gagal dan job iPhone dibatalkan ketika run baru masuk. Batas untuk langkah install berikutnya dinaikkan menjadi 240 detik, tanpa mengubah batas kelulusan uji TLS atau aplikasi.

## EXECUTED · macOS Intel · 4663a7d

[Build kedua target](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180706989/job/164683769802) PASS pada macOS 26.7.3 x86_64, Xcode 26.6 build 17F113, SDK macOS 26.5 dan iOS 26.5. Konfigurasi Debug, CODE_SIGNING_ALLOWED=NO. Deployment target macOS 14 dan iOS 17 hanya tervalidasi saat kompilasi. Kedua versi minimum tersebut belum diuji runtime.

[Uji native](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180706989/job/164683770189) pada runner macos-26-intel, macOS 26.7.3, Swift mode 5. Delapan kelompok PASS, [pengulangan](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53181855935/job/164687167182) juga PASS 8/8. Tidak ada akses perangkat milik pengguna.

| Kasus | Bukti yang diperiksa |
|---|---|
| 1 · Invite dan integer | Generate dan parse teks QR, tolak dua bentuk tidak sah, big-endian. Tidak memindai kamera. |
| 2 · Media | VideoToolbox encode dan decode seluruh 30 buffer NV12 sintetis 1920×1080. Luma piksel pertama berganti 48/192 dengan galat absolut <12. Tolak AVCC terpotong dan payload terlalu besar. Enqueue satu frame lalu bersihkan counter. |
| 3 · Input prematur | Kode diterima sesudah TLS, tap sebelum izin menutup sesi tanpa increment. |
| 4 · PSK salah | Error TLS -9820, peer ditutup sebelum timeout, tanpa kode atau frame. |
| 5 · Invite kedaluwarsa | Deadline fixture sudah lewat sebelum hello. Peer ditutup tanpa kode atau frame. Tidak mengukur timer UI 60 detik. |
| 6 · View-only → kontrol → revoke | Satu frame H.264 sama byte demi byte, tap setelah izin menaikkan counter satu kali. Host mencabut izin dan memutus peer. Tidak ada increment kedua. |
| 7 · Pembatalan | Host dan model Phone menampilkan kode sama. Stop pada fase perbandingan membersihkan state koneksi. |
| 8 · Frame macet | Model Phone menerima view-only dan satu frame, izin host tidak mengaktifkan toggle lokal. Tap saat toggle mati tidak mengubah counter. Saat frame berikutnya ditahan, timer menutup sesi, menghapus izin dan mereset penghitung video. |

Kasus 3–8 memakai Network.framework TLS 1.2 PSK pada IPv4 loopback. Kasus 7–8 memakai state machine Phone di macOS. Kasus 6 memakai peer pengujian untuk mengirim tap langsung ke Host. Belum ada bukti aksi pengguna melalui tombol iPhone atau tampilan aktual setelah flush.

### Waktu media sintetis

Empat job independen menjalankan fungsi encode dan decode yang sama. Pengukuran serial meliputi inisialisasi, alokasi buffer, polling, encode, decode dan pemeriksaan validitas. Seluruh job memproses 30/30 frame dengan nol skip yang tercatat, total tiap job 27.911 byte payload. Tidak ada input berpacu dengan jam nyata. Warna polos sangat mudah dikompresi.

| Commit | Waktu serial | Hasil uji media |
|---|---:|---|
| [24b5382](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180021757/job/164681385319) | 2,123 s | PASS media, FAIL timeout kunci salah pada uji terpisah |
| [a837d39](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180398387/job/164682572720) | 2,853 s | PASS |
| [4663a7d](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180706989/job/164683770189) | 1,888 s | PASS |
| [4663a7d ulang](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53181855935/job/164687167182) | 2,529 s | PASS |

Keempat waktu melampaui satu detik untuk 30 frame serial. Klaim 30 fps realtime tetap belum terbukti. Profil hardware encoder, screen capture, layar fisik dan transport Wi-Fi belum diukur.

## Peluncuran PhoneLab · 4663a7d

[Run Intel iOS 18.6](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180863203) PASS pada kedua simulator. Build unsigned untuk iphonesimulator, boot, install, launch dan pemeriksaan keberadaan PID sesudah lima detik berjalan sukses. Selisih timestamp log simctl install hingga simctl launch adalah sekitar 175 detik pada [iPhone 16 Pro](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180863203/job/164684081064) dan 119 detik pada [iPad Pro 11 inci (M4)](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180863203/job/164684081362). Keduanya melebihi batas lama. Angka ini mengukur tahap instalasi di CI. Tidak ada pengukuran waktu buka UI, interaksi, keterbacaan, kamera, pairing atau kecepatan stream pada simulator.

[Run Intel iOS 26.5](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53181855935) PASS 4/4 job. Build MacLab dan PhoneLab, uji native, peluncuran [iPhone 17 Pro](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53181855935/job/164687167398) dan [iPad Pro 13 inci (M5)](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53181855935/job/164687167586). PID kedua aplikasi terdeteksi lima detik setelah launch. Durasi tahap instalasi sekitar 126 dan 88 detik. Model virtual tidak mengidentifikasi hardware host penguji.

[Run arm64 iOS 18.6](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180722964) parsial. [iPhone 16 Pro](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180722964/job/164683625602) PASS pada image macos-15-arm64. [iPad](https://github.com/AndiAbi4925/Mactos.id/actions/runs/53180722964/job/164683625313) BLOCKED karena job dibatalkan setelah 15 menit dalam antrean tanpa runner atau langkah yang dieksekusi. Tidak ada hasil native MacLab arm64.

## Lanjutan dari 2c157df · 2027-01-01 UTC

Pada cabang lokal test/phase-03-device-checks, source apple/ tetap sama dengan 2c157df. Uji versi 27.3 memakai data sintetis hanya untuk pemeriksaan parser. Tabel dukungan resmi mengizinkan konfigurasi yang dilaporkan. Bukti instalasi, signing, pairing dan performa masih perlu diperoleh dari perangkat. [Panduan operator](PHYSICAL.md) memisahkan hasil perangkat dari CI dan data dummy.

| Pemeriksaan | Status dan bukti |
|---|---|
| Akses perangkat | BLOCKED di lingkungan Linux x86_64, tanpa Xcode, xcrun atau koneksi ke perangkat. Script menolak Linux dengan kode 2. |
| Build Xcode 27.3, capture, kamera, Bonjour, LAN, Stop dan p95 fisik | NOT TESTED. Hasil CI 26.6 di atas tetap historis. |
| Alat uji perangkat | PASS 9/9 sintetis. Penyaringan simulator, perangkat ambigu, penyensoran data, error build, kelengkapan smoke dan penghitungan p95 termasuk timeout. |
| Probe agent | PASS terbatas untuk sinyal awal tiga CLI. Dua kali verifikasi event Codex dan Claude, penolakan autentikasi Antigravity terkonfirmasi. [Rincian dan kegagalan awal](../research/AGENT-FEASIBILITY.md). |
| Fixture agent | PASS 7/7. Angka ini mencakup lima kasus sebelumnya dan dua kasus untuk ACP. |
| Tugas, output, respons agent dan persetujuan stack | BLOCKED. Tidak ada pengujian berbayar. |

Belum ada keputusan melanjutkan fase berikutnya.

## Bukti operator Mac · 2027-01-01 UTC

Ringkasan dari keluaran Terminal yang diberikan pemilik. Hanya agregat yang dicatat. Tidak ada akses langsung dari Cloud. Branch terlihat sebagai poc/phase-03. SHA lokal dan keadaan source saat pengujian belum terverifikasi.

- PASS 8/8 uji native di Mac yang dilaporkan pemilik. Invite, framing, VideoToolbox, TLS, penolakan tap, PSK salah, expiry, transfer satu frame, izin, pencabutan, pembatalan, video macet dan pembersihan state tercakup. Error TLS -9820 terjadi di kasus sengaja memakai PSK salah dan kasus tersebut PASS.
- Satu run sintetis 30 frame dengan 14.383 byte dalam 0,793542 detik serial. Tidak mengukur 1080p30 pada Wi-Fi atau p95 input-to-display.
- Peringatan API AVFoundation pada macOS 27 terlihat untuk status renderer. Catat migrasi dan uji kembali deteksi renderer gagal serta penolakan tap sebelum mengganti API. Tidak ada perubahan Swift pada checkpoint ini.
- BLOCKED pada percobaan preflight. Folder hasil ekstraksi tidak ditemukan. Checkout 2c157df tidak memuat tools/mac-preflight.sh. Perintah open saja belum membuktikan keberhasilan build aplikasi. Lihat [cara menjalankan dari checkout lama](PHYSICAL.md).
- NOT TESTED dalam bukti ini untuk deteksi iPhone, build kedua target, signing, kamera, capture, QR, Wi-Fi, revoke fisik dan latency. Uji sintetis alat operator kini PASS 11/11 di Linux, termasuk validasi folder dan kelanjutan build jika iPhone tidak tersedia.

## Bukti operator kedua · 2027-01-01 UTC

- PASS untuk peluncuran MacLab lewat Xcode My Mac. Status Stopped dengan tombol Capture my dummy window sesuai keadaan awal. Terminal mengonfirmasi Apple M4 arm64 dan macOS 27.3.1. Tidak ada bukti capture aktif atau frame pada cuplikan ini.
- BLOCKED untuk preflight CLI sebelum deteksi iPhone. xcodebuild -version keluar dengan kode 1. Penyebab belum terkonfirmasi karena pemeriksa lama menyembunyikan stderr. Percobaan kedua dari home gagal pada pengecekan root proyek. Kegagalan ini terpisah dari hasil peluncuran GUI.
- PASS 14/14 kasus sintetis di Linux untuk pemeriksa baru termasuk klasifikasi error tersensor, pilihan DEVELOPER_DIR eksplisit dan fallback sementara bila hanya Command Line Tools yang terpilih. Eksekusi revisi baru pada Mac belum terverifikasi.
- NOT TESTED berdasarkan bukti yang diterima untuk preview dummy, uji Stop, build unsigned kedua target via Terminal, PhoneLab fisik, capture lintas LAN dan p95. Jangan menyimpulkan penyebab dari satu baris log sistem tanpa hasil capture.

## Bukti operator ketiga · 2027-01-01 UTC

Hasil berikut menggantikan status preflight sebelumnya. Sumber adalah keluaran yang disampaikan operator sebelum patch 415add1. Versi Git lokal persis belum terlihat. Bukti visual mentah tidak disimpan.

| Pemeriksaan | Hasil |
|---|---|
| Toolchain | PASS. Setelah DEVELOPER_DIR diarahkan ke Xcode penuh pada sesi Terminal, Xcode 27.3 build 27C47 dan SDK macOS/iOS 27.3 terdeteksi. |
| Perangkat | PASS deteksi. Xcode melaporkan iPhone 17 Pro fisik tersedia pada iOS 27.3. |
| Build unsigned | PASS MacLab dan PhoneLab, serta 8/8 uji sintetis dan loopback. |
| Provider | Ketiga nama CLI ada di PATH. Status akun, versi terpasang dan sesi agent pada Mac tidak diuji. |
| Preview MacLab | FAIL saat memulai capture. Pesan lama Check Screen Recording permission and codec muncul dari catch gabungan. Tahap dan penyebab spesifik belum diketahui. Uji encoder sintetis yang berhasil tidak memvalidasi capture. |
| Pengujian lanjutan | BLOCKED sampai preview tunggal dan Stop lolos. Signing iPhone, kamera, pairing, LAN, input dan p95 belum diuji. |

Patch lokal 415add1 mempersempit pencarian jendela, menunggu registrasi jendela, menyaring error per tahap dan mensyaratkan frame baru sebelum membuka undangan. Pemeriksaan struktur proyek, 14 uji alat QA, 7 uji fixture agent dan sintaks shell lulus di Linux. Penerapan dan pembatalan patch diuji pada salinan 2c157df. Build Swift, assertion tambahan dalam smoke test dan preview pascapatch belum diuji pada macOS. Jangan membawa hasil build sebelum patch ke versi baru.

## Bukti operator keempat · 2027-01-01 UTC

Bukti baru menunjukkan MacLab berjalan sesudah perubahan capture. Tampilan konsisten dengan patch 415add1. SHA lokal persis tidak terlihat. Hasil di bawah menggantikan status startup sebelumnya. Tidak ada rekaman atau log mentah yang disimpan.

| Pemeriksaan | Status dan batas bukti |
|---|---|
| Startup capture lokal | PASS awal. Status Local preview • dummy window, indikator sistem dan tombol Stop Sharing / Revoke terlihat. Pada kode 415add1, transisi ke status ini mengharuskan minimal satu frame masuk antrean kurang dari 0,5 detik sebelumnya. Penyebab tunggal kegagalan lama belum terisolasi. |
| Uji native pada Mac penguji | PASS 8/8. VideoToolbox sintetis 30 frame, 14.383 byte, 0,787833 detik serial. Error -9820 berada dalam uji PSK salah yang lulus. Warning deprecation AVFoundation tetap ada. Hasil ini tidak mengukur fps LAN. |
| Isi dan kelancaran preview | Belum terkonfirmasi. Jendela sumber menutupi sebagian besar preview. Perlu mengamati jam, progress dan queued tanpa window lain ikut terekam. |
| Stop dan pengulangan | NOT TESTED pada bukti ini. Lakukan tiga siklus lengkap. Konfirmasi status Stopped, jendela dummy tertutup, gambar bersih dan indikator capture MacLab berakhir. |
| PhoneLab fisik | NOT TESTED untuk signing, peluncuran di perangkat, kamera, pairing, stream LAN, revoke dan p95. Penemuan iPhone dan build unsigned sebelumnya tidak membuktikan instalasi. |

Langkah berikut ada di [panduan fisik](PHYSICAL.md). Tidak perlu mengulang penerapan patch pada checkout yang sudah menjalankannya.

## Bukti operator kelima · 2027-01-01 UTC

**PASS untuk isi preview lokal pada satu pengamatan.** Di dalam preview terlihat jendela dummy dengan penghitung, waktu dan progress. Jendela kontrol yang menutupi sumber di desktop tidak tampak dalam gambar preview. Tombol Stop Sharing / Revoke dan Invite one iPhone on Wi-Fi terlihat. Ada pita hitam di kanan dan perbedaan warna biru antara sumber dan preview. Periksa rasio aspek termasuk bilah judul dan reproduksi warna dengan fixture yang sama. Penyebab belum dipastikan.

| Counter pada satu cuplikan | Nilai | Interpretasi |
|---|---:|---|
| Capture | 4.108 | Frame lengkap yang masuk jalur encode |
| encoder skips | 1 | Sekitar 0,024% dari Capture, termasuk potensi encoder sibuk atau frame yang dilewati VideoToolbox |
| queued | 4.107 | Jumlah kumulatif enqueue lokal. Tidak mengukur kedalaman antrean atau presentasi akhir |
| network skips | 0 | Sesi masih lokal. Belum ada bukti pengiriman LAN |

Angka ini tidak menyediakan durasi sesi terukur. FPS berkelanjutan, kelancaran gerak, p95 dan kualitas jaringan belum dapat ditentukan. Konfirmasi tiga siklus preview dan Stop sebelum pengujian perangkat kedua. Cukup laporan teks tanpa gambar atau kode pairing.

## Uji view-only pada iPhone fisik · 2027-01-01 UTC

**PASS untuk satu sesi pairing dan penayangan awal.** Operator melaporkan pemindaian QR berhasil. PhoneLab pada iPhone menampilkan jendela dummy Mac, label View only, penghitung 0 dan tombol Disconnect. Kontrol input belum tampil. Bukti perangkat berasal dari operator. Cuplikan mentah tidak disimpan.

PhoneLab menunjukkan 204 queued pada 29,4 fps. Ini rata-rata frame yang masuk renderer sejak enqueue pertama pada sesi tersebut. Target 1080p30 berkelanjutan, jumlah frame yang benar-benar tampil, serta latency p95 masih NOT TESTED.

Hasil kontrol dan revoke fisik masih terbuka. Di MacLab pilih Permit dummy counter only. Periksa tombol increment masih nonaktif selama Enable dummy control mati. Nyalakan toggle dan kirim satu tap. Penghitung pada Mac dan iPhone harus bertambah tepat satu. Pilih Revoke control and end. Periksa gambar hilang dan tombol kontrol hilang. Koneksi berikutnya perlu undangan baru. Uji Stop Sharing secara terpisah pada sesi berikutnya.

## Input dummy pada iPhone fisik · 2027-01-01 UTC

**PASS untuk satu tap.** Operator melaporkan penghitung menjadi 1 setelah menekan Increment dummy counter setelah izin Mac dan toggle iPhone aktif. Verifikasi ini melalui laporan operator. Tampilan kedua perangkat secara bersamaan, uji penolakan fisik saat toggle mati, revoke dan latency masih menunggu bukti.

## Sampel Wi-Fi dua menit · 2027-01-02 UTC

Operator melaporkan **29,4 fps** di PhoneLab pada akhir uji view-only dua menit. Angka pada layar adalah rata-rata frame yang masuk ke renderer. Frame yang benar-benar tampil dan p95 belum diukur. Freeze atau disconnect selama uji belum dilaporkan.

## Stop Sharing pada iPhone fisik · 2027-01-02 UTC

**PASS untuk penghentian sesi view-only dari Mac.** Operator melaporkan PhoneLab kembali ke Scan private invite setelah Stop Sharing. Pencabutan dari sesi dengan kontrol aktif dan waktu pembersihan frame masih perlu diuji.

## Pencabutan kontrol pada iPhone fisik · 2027-01-02 UTC

**PASS untuk hilangnya preview setelah pencabutan.** Operator mengonfirmasi tampilan hilang setelah Revoke control and end pada sesi dengan kontrol diaktifkan. Status layar setelahnya dan waktu pembersihan belum diukur. Uji saat PhoneLab masuk latar belakang dan saat jendela dummy ditutup masih terbuka.

## PhoneLab masuk latar belakang · 2027-01-02 UTC

**PASS pada satu percobaan.** Operator membuka Home Screen saat sesi view-only aktif dan membuka kembali PhoneLab. Layar kembali ke Scan private invite. Pengamatan ini mengonfirmasi tampilan awal tanpa pemulihan sesi otomatis pada percobaan tersebut.

## Jendela sumber ditutup · 2027-01-02 UTC

**PASS pada satu percobaan.** Operator mengonfirmasi MacLab menampilkan Dummy closed dan PhoneLab kembali ke Scan private invite setelah jendela dummy ditutup saat view-only. Waktu dari penutupan sampai gambar hilang belum diukur.

## Latency fisik ditunda · 2027-01-02 UTC

**NOT TESTED.** Operator memilih melewati uji tap sampai perubahan gambar pada iPhone karena hanya tersedia satu ponsel. Angka 29,4 fps pada uji Wi-Fi tetap dicatat sebagai laju enqueue. Tidak ada sampel latency atau hasil p95.
