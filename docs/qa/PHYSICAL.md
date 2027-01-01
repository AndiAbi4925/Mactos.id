# Uji fisik Tahap 03

Gunakan satu Mac dan satu iPhone yang Anda kuasai. Paket ini berisi source aplikasi yang sama dengan 2c157df. Uji di Cloud hanya memvalidasi alat bantu dan sebagian perilaku CLI. Uji native sintetis di Mac pemilik tercatat di [laporan](POC-REPORT.md).

## Checkout lama tanpa mac-preflight.sh

Jika checkout sudah memuat apple/ dan tools/apple-smoke.sh, gunakan file device_lab.py dari revisi 0d686e9 atau lebih baru. Jalankan dari root repo tepercaya dengan iPhone terhubung. Contoh untuk file yang disimpan di Downloads

```sh
xcrun python3 -I "$HOME/Downloads/device_lab.py" --project . --iphone --build
```

Untuk lokasi lain, seret file dari Finder ke Terminal sesudah mengetik `xcrun python3 -I `, lalu tambahkan ` --project . --iphone --build`. Tidak perlu mengganti branch, mengubah signing, mengekstrak ZIP atau menghapus perubahan lokal. Jika iPhone belum terdeteksi, build unsigned dan smoke tetap dicoba. Status akhir tetap BLOCKED selama verifikasi iPhone tertunda. Langkah pemeriksaan awal dengan ZIP di bawah adalah jalur alternatif.

## Jika GUI berjalan tetapi Xcode CLI keluar dengan kode 1

Kembali ke root Mactos.id. Bila perintah terakhir yang mengubah direktori adalah cd dari root proyek ke home, cd - akan kembali ke root tersebut. Pastikan apple/RemoteLab.xcodeproj tersedia. Jalankan xcodebuild -version secara lokal. Jika Xcode penuh terpasang di lokasi standar, pemeriksa lama dapat memakai override khusus satu proses

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun python3 -I "$HOME/Downloads/device_lab.py" --project . --iphone --build
```

Gunakan lokasi aktual bila berbeda. Pemeriksa baru juga didistribusikan dengan nama device_check.py. Ia melaporkan kategori kesalahan yang disaring dan dapat mencoba lokasi standar bila Command Line Tools terpilih. Tidak perlu sudo atau mengubah pengaturan global. Jangan kirim output mentah yang mencantumkan lokasi pengguna.

## 1. Periksa versi dan koneksi

Ekstrak ZIP, buka Terminal di direktori yang memuat apple/ dan tools/. Gunakan Xcode penuh yang sudah terpasang. Hubungkan iPhone uji lewat USB, buka kuncinya dan periksa Device Hub Xcode. Hanya pemilik yang boleh menyetujui trust dan izin development pada perangkat sendiri.

```sh
bash tools/mac-preflight.sh --iphone --build
```

Perintah ini memeriksa CPU M4, arsitektur arm64, versi OS, Xcode dan SDK. Pemeriksaan iPhone memakai daftar perangkat Xcode lokal dan hanya melaporkan kecocokan satu iPhone 17 Pro fisik yang tersedia serta versi iOS. Data mentah perangkat tidak disimpan oleh script. Pengecekan PATH tidak menjalankan CLI agent. Build unsigned dilakukan di direktori sementara lalu uji native sintetis dijalankan pada loopback. Script tidak menginstal aplikasi, tidak melakukan signing, tidak mengambil layar, tidak membuka akses LAN, dan tidak mengirim ringkasan.

- Jika hanya ingin memeriksa Mac, gunakan `bash tools/mac-preflight.sh`. Tambahkan `--build` untuk build dan smoke tanpa pemeriksaan iPhone.
- Jika xcdevice tidak tersedia, format keluarannya berbeda atau iPhone belum dikenali, catat BLOCKED. Cek perangkat secara manual di Xcode. Daftar simulator tidak cukup. Uji Mac tetap bisa berjalan dengan `--build`.
- Jika Xcode belum siap, periksa pemilihan Command Line Tools dan versi SDK secara lokal. Jangan menginstal otomatis atau membeli langganan. Jika build gagal, lihat [perintah build](REPRODUCE.md) di Mac untuk diagnosis. Kirim hanya kategori error setelah menyensor path, nama dan ID.
- `PASS 8/8` meliputi data sintetis dan koneksi loopback. Signing dan pemasangan fisik tetap perlu diuji. Versi dan target yang didukung tersedia di [tabel Apple](https://developer.apple.com/xcode/system-requirements/).

## 2. Jalankan pengujian dengan pengawasan pemilik

Jika status Local preview • dummy window sudah terlihat, geser jendela biru melalui bilah judul agar jendela Remote Lab • Mac tidak tertutup. Biarkan keduanya terbuka. Bandingkan gerakan jam dan progress sumber dengan gambar di dalam preview. Penghitung utama 0 wajar sebelum input diizinkan. Verifikasi queued bertambah. Tekan Stop Sharing / Revoke, periksa status Stopped, jendela dummy tertutup, preview kosong dan indikator capture untuk MacLab berakhir. Uji tiga siklus lengkap sebelum LAN.

Saat memilih scheme PhoneLab, pilih iPhone fisik di menu tujuan Xcode. Jika perlu, atur Team yang sudah diizinkan di target PhoneLab → Signing & Capabilities. Simpan konfigurasi signing dan bundle ID pribadi hanya pada salinan lokal. Pastikan MacLab dan PhoneLab berjalan bersamaan sebelum membuat undangan. Bila berganti scheme menghentikan MacLab, buka kembali MacLab dari hasil build lokal setelah PhoneLab terpasang.

```sh
open apple/RemoteLab.xcodeproj
```

Ikuti [reproduksi bagian 2 dan 3](REPRODUCE.md) dan [kriteria berhenti](../SECURITY.md). Gunakan signing development yang sudah diizinkan. Perubahan Team ID atau bundle ID hanya pada salinan lokal. Bila signing terblokir, uji Mac secara terpisah. Tidak perlu izin Accessibility.

1. Jalankan MacLab. Ulang tiga kali preview dan Stop. Layar hanya boleh berisi jendela dummy, tanpa desktop atau QR.
2. Jalankan PhoneLab di perangkat fisik pada Wi-Fi privat yang sama. Putuskan pairing pertama saat membandingkan kode. Tidak boleh ada frame sebelum persetujuan. Untuk percobaan selanjutnya, gunakan undangan baru dan konfirmasi hanya jika kode cocok.
3. Pastikan view-only. Izin Mac saja tidak boleh otomatis mengaktifkan toggle kontrol iPhone. Sesudah kedua izin aktif, satu tap Increment harus menaikkan counter satu kali. Cabut kontrol dan periksa kedua sisi.
4. Uji Stop Sharing, penutupan jendela, dan background iPhone di sesi baru terpisah. Tidak boleh ada akses ulang otomatis. Ukur waktu stop host dan pembersihan tampilan iPhone secara terpisah. Jika ada akses tak sah atau frame lain, berhenti dan catat FAIL.

## 3. Latency dari pengamatan fisik

Gunakan kamera eksternal yang tersedia dan diizinkan, setelah QR hilang. Tanpa kamera, tandai input-to-display NOT TESTED. Untuk setiap run gunakan satu rekaman dengan laju frame konstan yang diketahui. Catat indeks frame kontak jari dan frame pertama saat perubahan terlihat. Contoh berikut hanya menunjukkan format.

```csv
run,fps,contact,changed
1,120,12,24
1,120,145,timeout
```

Simpan CSV lokal di luar repo, tanpa data pribadi. Nomor run 1–3, fps bilangan bulat sesuai rekaman asli, tanpa faktor slow motion. Jeda antar-kontak minimal satu detik. Catat timeout sebagai `timeout`. Jangan pernah membuang percobaan gagal. Jalankan sesudah warm-up 30 detik dan tiga run LAN masing-masing 120 detik, minimal 100 tap per run.

```sh
xcrun python3 -I tools/tap_report.py < "$HOME/Downloads/taps.csv"
```

Alat ini hanya menghitung statistik dari anotasi. Penguji memverifikasi waktu warm-up, durasi, kondisi LAN, urutan perubahan dan sumber rekaman. Median dan p95 nearest-rank dihitung atas tap terkonfirmasi per run. Jumlah tanpa konfirmasi tetap ditampilkan. Run yang kurang dari 100 tap atau memiliki timeout ditandai BLOCKED untuk ditinjau. P95 tepat 150 ms gagal terhadap syarat ketat <150 ms. Ringkasan FAIL jika ada run lengkap yang gagal, BLOCKED jika bukti belum lengkap dan tidak ada kegagalan pada run lengkap. Kelulusan latency tidak menyatakan 1080p30 tercapai. Ukur presentasi aktual terpisah dari enqueue.

## 4. Ringkasan yang dapat dikirim

```text
macOS / Xcode / SDK macOS / SDK iOS / iOS =
iPhone fisik tersedia di Xcode = ya / tidak / belum diperiksa
MacLab unsigned / PhoneLab unsigned / native smoke =
Signing dan run perangkat =
Preview dummy dan Stop 3x =
Tidak ada frame sebelum persetujuan / view-only / satu tap =
Revoke / Stop / background / bersih di kedua sisi =
1080p30 presented / p95 setiap run / tap tanpa konfirmasi =
CLI tersedia di PATH = codex / claude / agy / tidak diketahui
Hambatan tanpa identitas =
```

Pakai NOT TESTED bila belum dilakukan. Jangan kirim screenshot, kode, QR, serial, UDID, profil signing, alamat jaringan, token, transcript, video, CSV mentah atau log lengkap. Untuk agent gunakan [prosedur terisolasi](../research/AGENT-FEASIBILITY.md), terpisah dari sesi capture. Menampilkan ketersediaan CLI tidak memerlukan login.

## Memeriksa kegagalan awal preview · patch 415add1

Jika memakai checkout 2c157df, simpan patch di Downloads dan hentikan MacLab di Xcode. Jalankan dari root repo. Jika ada perubahan lokal pada ketiga file, tinjau diff dan gunakan checkout terpisah. Jangan timpa perubahan atau paksa patch. Pada paket ZIP yang sudah berisi revisi baru, lewati penerapan patch.

```sh
git status --short -- apple/Sources/Capture.swift apple/Sources/Host.swift tools/apple-smoke.swift
git apply --check "$HOME/Downloads/Mactos-Capture.patch" &&
git apply "$HOME/Downloads/Mactos-Capture.patch" &&
bash tools/apple-smoke.sh
```

Jalankan ulang MacLab lewat Xcode, pilih Capture my dummy window dan amati dua jendela. Tunggu sampai penghitung queued bertambah dan tampilan preview menunjukkan jam bergerak dari dummy yang sama. Lakukan Stop dan pastikan gambar bersih. Ulang tiga kali sebelum menguji LAN. Bila gagal, laporkan hanya teks status singkat dan kode angka.

| Pesan | Arti dan langkah |
|---|---|
| Screen Recording denied | ScreenCaptureKit melaporkan userDeclined. Pemilik dapat meninjau izin MacLab di System Settings → Privacy & Security → Screen & System Audio Recording. Jika disetujui, tutup dan buka ulang MacLab. Jangan mengubah izin aplikasi lain atau mereset TCC. |
| Dummy window unavailable | Identitas atau visibilitas jendela belum terverifikasi. Pertahankan jendela di Space aktif dan jangan minimalkan. Jangan beralih ke capture desktop. |
| Window lookup, Screen output, Stream start atau Stream stopped | Catat nama tahap dan kode. Kode saja tidak membuktikan penolakan izin. |
| H.264 setup atau encode, No first frame, Preview error | Catat label dan hasil smoke. Hentikan sebelum pairing. |

Untuk membatalkan hanya patch ini pada checkout lama, tanpa perubahan lanjutan yang bersinggungan

```sh
git apply --reverse --check "$HOME/Downloads/Mactos-Capture.patch" &&
git apply --reverse "$HOME/Downloads/Mactos-Capture.patch"
```
