# Spike tiga provider · 2027-01-01 UTC

Jangan membaca history global, token, file kredensial atau sesi aktif milik pengguna. Ada probe Linux nyata untuk tiga CLI. Pengujian event tugas dan approval tetap mock atau dokumentasi. Buka layar manual merupakan fallback UX, tidak membuktikan integrasi provider.

| Provider | Versi dan sumber | Auth, data dan biaya | Sinyal dan action |
|---|---|---|---|
| Codex | Installed Linux 0.172.0-alpha.2. Release GitHub saat akses 0.180.0. [App-server](https://developers.openai.com/codex/app-server/) | [ChatGPT atau API sesuai eligibility](https://developers.openai.com/codex/auth/). Plan dan [usage](https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan) menentukan batas. Workspace retention dan izin berlaku. Tidak membaca token. | REAL initialize dan thread/list dengan cwd kosong dan HOME baru. thread/start membuat sesi ephemeral read-only, thread/loaded/list mengembalikan ID yang sama, thread/read mengonfirmasi idle. ID palsu ditolak (-32600). Tanpa turn atau login. Event thread/status/changed, output dan requestApproval belum diuji. |
| Claude Code | Linux 2.1.358 sementara. [Release](https://github.com/anthropics/claude-code/releases/latest) v2.1.358 saat akses. [Hooks](https://code.claude.com/docs/en/hooks) | [SDK](https://code.claude.com/docs/en/agent-sdk/overview) tidak memberi izin umum menawarkan login atau rate limit claude.ai ke produk pihak ketiga. SDK bisa membutuhkan API berbayar. [Data policy](https://code.claude.com/docs/en/data-usage) tergantung akun. | REAL auth status menolak login yang tidak ada, dan agents --json --cwd mengembalikan array kosong. MOCK PermissionRequest disederhanakan. Usulan hook opt-in memetakan session_id dan event tanpa menyalin transcript. [canUseTool](https://code.claude.com/docs/en/agent-sdk/user-input) hanya dalam query yang sesuai. Belum ada bukti attach ke CLI eksternal. |
| Antigravity | agy Linux 1.6.7 sementara. [Remote Control work account](https://antigravity.google/docs/mobile/overview/) memiliki persyaratan tersendiri, bukan versi minimum adapter. | [Login resmi](https://antigravity.google/docs/install/), [quota](https://antigravity.google/docs/plans/) dan [penyimpanan interaksi](https://antigravity.google/terms/) sesuai plan. Tidak meminjam identitas CLI. | REAL conversations list kosong. ACP initialize v1 sukses, session/list membutuhkan login. MOCK active/idle dari [conversation metadata](https://antigravity.google/docs/cli/conversations/) hanya open/closed. [Hooks](https://antigravity.google/docs/hooks/) kandidat sinyal. [Headless](https://antigravity.google/docs/cli/headless/) tidak menyediakan prompt interaktif. Native approval sesi eksternal BLOCKED. |

## Spike berikutnya pada Mac yang diotorisasi

1. Gunakan profil OS pengujian yang bersih dan workspace dummy. Catat versi binary dari --version. Tanpa izin akun atau biaya, hentikan sebelum inference dan tandai BLOCKED.
2. Codex jalankan tools/probe.py. Selanjutnya uji event sesi fixture yang dibuka pemilik melalui app-server resmi. Bandingkan event aktual dengan status Mac. Pastikan sesi di luar cakupan tidak ditampilkan.
3. Claude aktifkan hanya hook resmi yang dipilih pemilik di fixture. Uji satu SessionStart atau Stop dengan output metadata minimal. Jangan merekam prompt, cwd lengkap, transcript atau secret. Verifikasi PermissionRequest kedaluwarsa setelah dijawab di Mac.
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
