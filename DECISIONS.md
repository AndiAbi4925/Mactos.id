# Keputusan

| ID | Tanggal UTC | Status dan alasan | Alternatif |
|---|---|---|---|
| ACC-01–05 | 2027-01-01 | Disetujui. Agent Companion + Open Remote, tiga provider, fallback resmi, evaluasi native dulu, tanpa belanja baru. | WebRTC tetap pembanding |
| ACC-06–11 | 2027-01-01 | Disetujui. Mac, Agent Desk, Settings. Trackpad default, view-only dahulu, daftar sesi terpadu, workspace kontekstual, izin observe dan respond terpisah. | Direct touch opsional |
| LAB-01 | 2027-01-01 | Repo, commit, push cabang PoC ke Mactos.id publik disetujui. Remote kosong, tidak menyentuh main atau mengubah visibility. | Repo privat baru tidak dapat dibuat melalui integrasi |
| LAB-02 | 2027-01-01 | Batas eksperimen yang dapat dibalik. Window dan counter dummy saja, satu invite sementara. Tujuan meminimalkan paparan selama validasi. | General desktop dan trust persisten menunggu audit |
| ADR-01–06 | 2027-01-01 | [Usulan](docs/ADR/README.md) menunggu pengukuran dan ACC. | Alternatif dan trade-off per ADR |

Belum ada persetujuan fase berikutnya, enrollment, tindakan agent berbayar, instalasi dependency, merge atau release.

### 2027-01-01 · ACC pengujian lanjutan

Pemilik memberi ACC push pembaruan pengujian ke poc/phase-03, GitHub Actions macOS standar gratis (log publik, tanpa signing atau secret pengguna), serta uji sementara CLI resmi Claude dan Antigravity terverifikasi tanpa login. Tidak ada perubahan persetujuan distribusi, arsitektur, anggaran atau fase. Runner Intel standar dipakai untuk build dan uji native. Runner arm64 standar juga dipakai untuk uji tambahan simulator. Perangkat fisik milik penguji belum terhubung.

| Keputusan uji | Alasan dan batas |
|---|---|
| LAB-03 · Perbaikan kompatibilitas SDK dan drain satu frame di queue serial | Build pertama gagal karena tipe cipher, kemudian encoder menunggu input berikutnya. Pertahankan satu frame aktif. Dampak performa perlu diukur. |
| LAB-04 · Tutup koneksi pada waiting karena TLS atau sesudah autentikasi | Kunci salah menghasilkan error TLS saat status waiting. Menunggu timeout menyisakan status menggantung. Jangan menurunkan cipher atau memakai ulang sesi. |
| LAB-05 · Model Phone diuji di macOS dengan endpoint loopback khusus LAB_TEST | Memeriksa izin dan pembersihan state tanpa TCC atau data pengguna. Kamera, UI dan jaringan perangkat tetap memerlukan uji tersendiri. |

### 2027-01-01 · Uji perangkat dan agent

- LAB-06. Pilihan QA lokal yang dapat dibalik. Preflight merangkum versi, membedakan perangkat fisik dari simulator dan tidak melaporkan identitas. Jika xcdevice tidak memberi hasil jelas, verifikasi manual di Xcode.
- LAB-07. Agar timeout tidak hilang dari sampel, alat menampilkan statistik tap terkonfirmasi dan menahan kelulusan run yang tidak lengkap. Ini aturan pelaporan konservatif. Ambang produk tidak berubah.
- LAB-08. Uji sementara tanpa login sesuai ACC terdahulu. Gunakan event resmi dan validasi ID pada profil terisolasi. Alternatif dengan login, tugas dan approval nyata menunggu ACC. Tidak ada perubahan arsitektur, fase atau publikasi.
- LAB-09 · 2027-01-01. Dukung pemeriksa mandiri dengan path proyek eksplisit karena paket ZIP tidak ditemukan pada Mac. Pertahankan perubahan pengguna dan jalankan build unsigned terpisah dari hasil deteksi iPhone. Migrasi API renderer macOS 27 menunggu validasi kompatibilitas. Pertahankan pemeriksaan keamanan input.
- LAB-10 · 2027-01-01. Pisahkan hasil GUI MacLab dan preflight CLI. Klasifikasikan error tanpa menampilkan log mentah. Coba Xcode.app hanya dalam proses pemeriksa saat Command Line Tools terdeteksi dan pemilihan eksplisit tidak ada. Jangan mengubah xcode-select global, memasang komponen atau menyetujui lisensi otomatis.
- LAB-11 · 2027-01-01. Pada macOS 14.4+ gunakan SCShareableContent.currentProcess untuk enumerasi jendela dummy. Tidak mencoba daftar global setelah error. Untuk sistem lebih lama jalur kompatibilitas tetap menyaring ID dan PID. Hentikan bila identitas tidak pasti. Ulang singkat hanya jika jendela belum muncul atau belum terlihat. Jangan meminta izin lebih luas berdasarkan pesan gabungan.
- LAB-12 · 2027-01-01. Terima bukti startup preview secara terbatas. Tetap gunakan tiga siklus preview dan Stop dari prosedur uji sebelum pairing. Penghitung enqueue tidak membuktikan presentasi atau performa LAN. Tunda migrasi API renderer sampai baseline perangkat terdokumentasi.
- LAB-13 · 2027-01-01. Terima kesesuaian isi dummy pada sampel visual. Catat pita hitam kanan dan selisih warna untuk diagnosis terpisah tanpa mengubah format capture atau mengklaim kualitas LAN.
- LAB-14 · 2027-01-01. Catat sesi fisik pertama sebagai PASS untuk pairing dan view-only awal. Gunakan kontrol dummy pada sesi yang sama untuk uji izin dua sisi dan revoke. Pakai sesi baru untuk menguji Stop secara terpisah. Hasil operator mengonfirmasi satu increment. Stop Sharing terkonfirmasi dari sesi view-only. Operator mengonfirmasi preview hilang setelah revoke pada sesi kontrol. Uji background PASS. Penutupan jendela dummy PASS pada sesi terpisah. Operator melewati pengukuran latency fisik karena perangkat rekam kedua tidak tersedia. Ambang p95 tetap berlaku dan belum terverifikasi.
- LAB-15 · 2027-01-02 · ACC pemilik. Tahap 03 ditutup dengan batas bukti yang tercantum di laporan. Stack kandidat untuk prototipe LAN memakai Swift, SwiftUI, ScreenCaptureKit, VideoToolbox H.264 dan Network.framework dengan Bonjour. Tunda keputusan trust persisten, transport produksi, VPN dan distribusi. Latency dan performa berkelanjutan berstatus NOT TESTED. Ketiga agent tetap dalam MVP. Tugas dan approval yang memerlukan akun terotorisasi berstatus BLOCKED.
- LAB-16 · 2027-01-02 · ACC pemilik. Buat commit yang teruji dan push checkpoint progres ke GitHub pada cabang kerja yang disepakati. Penutupan ini dipublikasikan ke poc/phase-03 dengan fast-forward. ACC untuk Tahap 04 masih diperlukan sebelum pengerjaan desain.

## Tahap 04 · 2027-01-02 UTC

- DESIGN-01. Pemilik menyetujui pengerjaan Tahap 04. Gunakan design/phase-04 dari 665681b untuk checkpoint desain. Pertahankan keputusan navigasi dan consent Tahap 02 serta batas bukti Tahap 03.
- Catatan persiapan. Mulai dengan alur consent dan keadaan provider yang sudah diketahui. Konfirmasi cakupan visual, pilihan nama dan tujuan file Figma dari brief sebelum mengerjakan desain tersebut.
- DESIGN-02. Gunakan file draft Figma untuk meninjau pairing dan consent berdasarkan keputusan yang sudah disetujui sambil menunggu brief lengkap. Nama perangkat, kode pasangan, warna dan copy pada wireflow adalah contoh untuk review.
- DESIGN-03. Eksplorasi Apple × Notion memakai type sistem, permukaan netral dan status eksplisit. Simpan studi visual di board terpisah dalam file draft yang sama. Palet dan copy masih kandidat. Isi lengkap arahan tambahan belum tersedia di workspace.

- DESIGN-04. Owner approval replaces the Agent Companion MVP with native Mac remote desktop. Earlier provider decisions and Apple × Notion boards are historical. Keep local-first design, approved LAN PoC and user-controlled session security. Playful Precision directions require review. The owner provides the illustrations.
- DESIGN-05. Candidate recommendation awaiting owner approval. Relay Ink, Soft Orbit and Signal Shapes are compared in [the visual review](docs/design/PHASE-04-REVIEW.md). Recommend Relay Ink for its balance of expressive onboarding and restrained session controls. Final name assets, display typography, materials and platform behavior are deferred to the approved direction and compatibility review.
