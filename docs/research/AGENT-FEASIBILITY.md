> Historical Phase 03 feasibility record. Superseded by the [remote desktop PRD](../PRD.md).

# Spike tiga provider · 2027-01-01 UTC

Jangan membaca history global, token, file kredensial atau sesi aktif milik pengguna. Ada probe Linux nyata untuk tiga CLI. Lihat pengujian tambahan di bagian akhir untuk hasil terbaru. Pengujian event tugas dan approval tetap mock atau dokumentasi. Buka layar manual merupakan fallback UX, tidak membuktikan integrasi provider.

| Provider | Versi dan sumber | Auth, data dan biaya | Sinyal dan action |
|---|---|---|---|
| Codex | Installed Linux 0.172.0-alpha.2. Release GitHub saat akses 0.180.0. [App-server](https://developers.openai.com/codex/app-server/) | [ChatGPT atau API sesuai eligibility](https://developers.openai.com/codex/auth/). Plan dan [usage](https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan) menentukan batas. Workspace retention dan izin berlaku. Tidak membaca token. | REAL initialize dan thread/list dengan cwd kosong dan HOME baru. thread/start membuat sesi ephemeral read-only, thread/loaded/list mengembalikan ID yang sama, thread/read mengonfirmasi idle. ID palsu ditolak (-32600). Tanpa turn atau login. Event thread/status/changed, output dan requestApproval belum diuji. |
| Claude Code | Linux 2.1.358 sementara. [Release](https://github.com/anthropics/claude-code/releases/latest) v2.1.358 saat akses. [Hooks](https://code.claude.com/docs/en/hooks) | [SDK](https://code.claude.com/docs/en/agent-sdk/overview) tidak memberi izin umum menawarkan login atau rate limit claude.ai ke produk pihak ketiga. SDK bisa membutuhkan API berbayar. [Data policy](https://code.claude.com/docs/en/data-usage) tergantung akun. | REAL auth status mendeteksi profil tanpa login. agents --json --cwd mengembalikan array kosong. Setup dan SessionStart terverifikasi pada --init-only. MOCK PermissionRequest disederhanakan. Usulan hook opt-in memetakan session_id dan event tanpa menyalin transcript. [canUseTool](https://code.claude.com/docs/en/agent-sdk/user-input) hanya dalam query yang sesuai. Belum ada bukti attach ke CLI eksternal. |
| Antigravity | agy Linux 1.6.7 sementara. [Remote Control work account](https://antigravity.google/docs/mobile/overview/) memiliki persyaratan tersendiri, bukan versi minimum adapter. | [Login resmi](https://antigravity.google/docs/install/), [quota](https://antigravity.google/docs/plans/) dan [penyimpanan interaksi](https://antigravity.google/terms/) sesuai plan. Tidak meminjam identitas CLI. | REAL conversations list kosong. ACP initialize v1 sukses, session/list membutuhkan login. MOCK active/idle dari [conversation metadata](https://antigravity.google/docs/cli/conversations/) hanya open/closed. [Hooks](https://antigravity.google/docs/hooks/) kandidat sinyal. [Headless](https://antigravity.google/docs/cli/headless/) tidak menyediakan prompt interaktif. Native approval sesi eksternal BLOCKED. |

## Spike berikutnya pada Mac yang diotorisasi

1. Gunakan profil OS pengujian yang bersih dan workspace dummy. Catat versi binary dari --version. Tanpa izin akun atau biaya, hentikan sebelum inference dan tandai BLOCKED.
2. Codex jalankan tools/probe.py. Periksa thread/started pada fixture dan unsubscribe melalui app-server resmi. Bandingkan event aktual dengan status Mac. Pastikan sesi di luar cakupan tidak ditampilkan.
3. Claude hanya memakai hook resmi yang dipilih pemilik di fixture. Ulangi SessionStart pada Mac dengan versi yang kompatibel. Stop dan PermissionRequest memerlukan pengujian lanjutan dengan persetujuan. Jangan merekam prompt, cwd lengkap, transcript atau secret. Verifikasi PermissionRequest kedaluwarsa setelah dijawab di Mac.
4. Antigravity gunakan profil terisolasi yang hanya memiliki conversation dummy. Daftar conversation dapat memuat judul dari prompt, sehingga jangan jalankan pada akun campuran. Uji SessionStart atau Stop resmi lalu bandingkan dengan status CLI. Jangan jalankan headless untuk memperoleh approval.
5. Selalu bedakan event yang berasal dari provider dan fixture. Hilangnya event, perubahan akun, mismatch identitas, atau timeout menonaktifkan aksi. Respons hanya jika request lengkap, belum digunakan dan dikonfirmasi ulang. Dilarang auto-retry.

Uji unit Python menunjukkan logika contoh terhadap data buatan saja. Belum ada Swift adapter atau test runtime otorisasi ketiga provider. Approval nyata, output, accuracy dan billing tidak diuji.

## Bukti tambahan CLI resmi · 2027-01-01 UTC

Profil baru tanpa login, tanpa prompt, tidak menyimpan identitas, tidak menggunakan API berbayar. Uji Claude dan Google memakai executable sementara yang dihapus setelah uji. Tidak ada pemasangan global atau perubahan PATH permanen. Gunakan versi resmi yang sudah disetujui. tools/agent_smoke.py menolak versi lain sampai ditinjau.

- [Claude Code setup](https://code.claude.com/docs/en/setup), [manifest linux-x64 2.1.358](https://downloads.claude.ai/claude-code-releases/2.1.358/manifest.json). SHA-256 binary sesuai b4867406bbf4053e627d466a46dde08b509962e4f0cd240deefc08ed440617d5. auth status --json mengembalikan loggedIn=false, authMethod=none, kode keluar 1. agents --json --cwd pada direktori dummy mengembalikan [] dan exit 0. Perintah agents menampilkan definisi subagent. Daftar kosong tidak membuktikan kemampuan menemukan sesi coding. Uji ini terbatas pada keadaan tanpa login dan workspace kosong.
- [Google install](https://antigravity.google/docs/install/), [manifest Linux amd64 bergulir](https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/linux_amd64.json). SHA-512 arsip 1.6.7 sesuai 2de21550d8eebf98b21e7c5bbb430dadece3dc66a1ae021cab3feeab2fe42b76fc5729f446f4d7158f645225034b78465dcbdbcda4b7cab20500744de58fba6b. agy conversations list --limit 1 melaporkan tidak ada sesi tersimpan. agy acp --disable-telemetry via stdio mengiklankan loadSession dan sessionCapabilities.list. Percobaan session/list di sandbox gagal karena bind loopback (-32603). Dengan loopback diizinkan, respons -32000 Authentication required terulang dua kali. Perlakukan sebagai Unauthorized, bukan No Session. Tidak ada panggilan login, loadSession atau prompt.
- Hash diverifikasi terhadap manifest asal lewat HTTPS, tanpa klaim verifikasi tanda tangan independen. Binary, arsip dan profil tidak disertakan di repo. Tidak ada kesimpulan kompatibilitas macOS dari pengukuran ini.

Reproduksi hanya setelah verifikasi asal binary dan ACC instalasi. Jalankan satu per satu dengan path absolut yang sudah disetujui:

```sh
python3 tools/probe.py
python3 tools/agent_smoke.py claude /path/to/verified/claude
python3 tools/agent_smoke.py agy /path/to/verified/agy
```

## Pengujian tambahan · 2027-01-01 UTC · branch test/phase-03-device-checks

Semua observasi berikut memakai profil sementara Linux dan workspace dummy. Tidak ada login, turn, prompt model, approval aktual, atau pembacaan file transcript. Binary Claude dan Antigravity diverifikasi ulang dengan manifest dan hash di atas, kemudian dibersihkan. Hasil belum memvalidasi macOS.

| Provider | Bukti baru | Batas dan syarat berikutnya |
|---|---|---|
| Codex 0.172.0-alpha.2 | 93b0f25, dua pengulangan PASS. Tepat satu thread/started dengan ID yang sama seperti respons thread/start, daftar loaded dan thread/read idle. thread/unsubscribe menghasilkan unsubscribed. | Unsubscribe hanya melepas langganan koneksi. Belum menguji thread/closed, status tugas aktif, delta output atau approval. Butuh sesi dummy dengan izin khusus untuk menguji turn. |
| Claude Code 2.1.358 | 42633b0, dua pengulangan PASS. --init-only dengan hook command lokal sementara menghasilkan Setup (init) dan SessionStart (startup) masing-masing sekali. ID sintetis dan cwd cocok. Helper hanya membuat tanda keberhasilan di direktori sementara. | Percobaan sandbox awal FAIL karena stdin hook kosong meski exit CLI 0. Uji ulang dengan izin proses yang sesuai berhasil. Startup tidak membuktikan percakapan, PermissionRequest, attach atau kanal respons. |
| Antigravity 1.6.7 | 0992bb9, PASS untuk klasifikasi status anonim. Daftar lokal kosong, ACP 1 mengiklankan loadSession dan list. Uji sandbox tidak mendapat respons yang diharapkan. Uji ulang dengan loopback tersedia menerima -32000 Authentication required. | Tampilkan kebutuhan autentikasi untuk ACP. Jangan menyimpulkan daftar sesi kosong dari error. Login, list terotorisasi, event sesi aktif dan approval tetap BLOCKED. Dua kasus uji sintetis tambahan menolak respons ambigu, paginasi atau ID salah. |

[OpenAI app-server](https://learn.chatgpt.com/docs/app-server) mendokumentasikan langganan dan masa tunggu setelah unsubscribe. [Claude Code Setup](https://code.claude.com/docs/en/hooks#setup) mendokumentasikan --init-only tanpa percakapan. Gunakan hanya profil uji bersih yang diizinkan. Jangan pasang hook ke workspace aktif atau mengirim stdout berupa instruksi. [Antigravity hooks](https://antigravity.google/docs/hooks/) memakai conversationId, workspacePaths dan hookEventName. Payload juga dapat memuat lastUserInput dan transcriptPath. Jangan simpan atau kirim payload. Kegagalan eksekusi hook pengguna/workspace bisa diabaikan provider. Jangan jadikan hook tersebut satu-satunya pengaman aksi.

**Keputusan untuk direview.** Pertahankan tiga target. Rekomendasi sementara adalah menampilkan status sesuai bukti dan menonaktifkan respons native sampai ada request resmi dengan identitas yang cocok dan konfirmasi pengguna. Pengujian lanjutan dengan akun atau inferensi menunggu ACC tersendiri. Fallback layar manual tetap bergantung pada keberhasilan jalur remote dan izin pemilik. PoC saat ini hanya menampilkan jendela dummy.

## Review Tahap 03 · 2027-01-02 UTC

python3 tools/test_fixtures.py lulus 7/7. python3 tools/probe.py mengulang sinyal sesi ephemeral Codex tanpa login atau turn dan lulus. Bukti CLI Claude dan Antigravity tetap berasal dari pengujian sebelumnya.

| Provider | Pemeriksaan berikutnya | Status |
|---|---|---|
| Codex | Amati status aktif, selesai dan satu potongan output dari tugas dummy melalui app-server resmi. | BLOCKED hingga akun dan tugas dummy diotorisasi. |
| Claude Code | Cocokkan lifecycle dan satu PermissionRequest dari sesi dummy dengan hook resmi opt-in. Konfirmasi jalur respons resmi secara terpisah. | BLOCKED hingga sesi dummy diotorisasi. |
| Antigravity | Uji session/list pada profil terisolasi yang berisi sesi dummy. Periksa ketersediaan event dan tindakan melalui API resmi. | BLOCKED. Respons anonim meminta autentikasi. |

Ketiga agent tetap target MVP. Tinjau kelayakan status read-only lebih dahulu. Klaim tentang respons native memerlukan pengujian interface resmi dan konfirmasi pemilik.

### Pemeriksaan autentikasi Codex tanpa login

Pada 2027-01-02 UTC, app-server 0.172.0-alpha.2 mengembalikan account null dan requiresOpenaiAuth true untuk account/read dengan refreshToken false pada profil sementara. Thread dummy tetap dapat dibuat, dibaca sebagai idle dan dilepas. Uji ini tidak meminta turn, membuka profil akun pemilik atau mengirim prompt. Akun terotorisasi dan eksekusi tugas masih dibutuhkan untuk menguji status aktif dan output nyata.
