# Threat model dan batas penggunaan

**Validasi terbatas pada [uji sintetis dan loopback](qa/POC-REPORT.md).** Izin OS, discovery dan keamanan lintas perangkat masih perlu verifikasi. Hanya untuk dua perangkat milik penguji di Wi-Fi privat. Aset utama meliputi frame, invite, kemampuan input, identitas peer, metadata provider dan izin owner. Batas trust berada di TCC macOS, proses Companion, radio LAN, ponsel dan antarmuka provider. Anggap LAN, Bonjour, data provider dan peer belum dikenal sebagai tidak tepercaya.

| Ancaman | Kontrol PoC dan verifikasi negatif | Sisa risiko / gate |
|---|---|---|
| Host palsu di Bonjour | Nama acak, TLS-PSK dan kode dicocokkan pemilik. QR berbeda tidak boleh menampilkan frame. | QR bocor membatalkan asumsi. Belum ada persistent pinning. |
| Client tidak dikenal | Tanpa PSK dan persetujuan Mac tidak ada frame. Tolak approval dan pastikan frame nol. | Client pertama bisa menghabiskan undangan. Ulang dengan QR baru. |
| Ponsel hilang | Stop Sharing / Revoke menutup link, listener dan capture. Uji putus dan reuse QR pada perangkat sendiri. | Tidak ada trust persisten. Periksa berapa lama frame terakhir tertahan di ponsel. |
| Invite lama atau replay | TTL, listener sekali pakai, PSK baru dan sequence per arah. Periksa timeout dan duplikasi via fixture offline. | Belum ada uji replay aktual. |
| Frame rusak, flood | Batas panjang, tipe, arah, sequence dan rate, antrian terbatas, decoder OS. Kasus uji lokal length 0, melebihi 2 MiB, AVCC terpotong, dimensi salah. | Batas per interval bukan penangkal semua DoS. Uji tekanan memori. |
| Izin dicabut atau kontrol kedaluwarsa | Kontrol default off, gate host, hanya penghitung. Disable host memutus seluruh sesi. Tutup window dummy dan uji Stop. | TCC bisa memerlukan relaunch. Tidak ada Accessibility injection. |
| Frame terlambat | Pause melalui freshness gate dan stop saat stale. | Enqueue belum membuktikan frame tampil. Wajib acknowledgment dan umur frame sebelum memperluas input. |
| Data pribadi, QR atau rahasia masuk log | Filter satu window PID sendiri, tanpa audio, file, clipboard atau logging payload. Matikan screen recording lain saat pairing. | OS crash reports, app switcher, kamera lain, dan memori sementara masih perlu audit. |
| Provider berubah atau prompt menyesatkan | Tidak ada tindakan provider dalam aplikasi. Gunakan dummy dan verify ulang request resmi di masa depan. | Sumber output harus dianggap untrusted. Tidak boleh memicu tindakan dari teks. |
| Dependency berbahaya | Target Apple tidak memakai dependensi eksternal. FFmpeg dan CLI hanya alat yang ada di lab. | Pin toolchain, review source, checksum, SBOM, lisensi dan provenance sebelum menambah package. |
| Sleep, lock, lid, background | Stop pada notifikasi sleep atau session resign, tutup link saat mobile tidak aktif. | Notifikasi tersebut tidak menjamin deteksi semua lock. Stop manual sebelum meninggalkan perangkat. |

### Audit izin

- macOS Screen Recording hanya lewat izin OS jika diminta. Tidak mengubah TCC. macOS dapat memperlakukan window milik aplikasi sendiri secara khusus. Uji ini tidak membuktikan kesiapan capture lintas aplikasi. Tidak memerlukan Full Disk Access, administrator, Accessibility, driver atau ScreenCaptureKit entitlement privat.
- iPhone memerlukan kamera untuk QR dan Local Network. Kedua Info.plist mendeklarasikan tujuan jaringan dan tipe Bonjour. Tidak ada entitlement multicast ad hoc. Jika izin ditolak, perbaiki melalui Settings. Jangan mematikan firewall. Bila koneksi terhalang, tandai BLOCKED.
- MacLab build development lokal dengan App Sandbox off, tanpa target App Store. Tidak untuk distribusi. Sandbox Mac App Store wajib dan jalur input/izin harus diuji terpisah. Evaluasi entitlement sandbox network.server untuk listen serta network.client jika memulai koneksi. Jangan menambah entitlement tanpa kebutuhan terbukti.
- Konfigurasi OS dan keanggotaan diperiksa sebelum signing. Personal Team memiliki batas provisioning. Developer ID dan notarization dipertimbangkan hanya sesudah ACC. Review Apple 2.5.14 dan 4.2.7 khususnya jika aplikasi dianggap mencerminkan software tertentu. Tidak ada jaminan review atau tafsir bahwa VPN memenuhi syarat LAN.

### Kriteria berhenti

Frame sebelum approval, input tanpa dua izin, frame dari window lain, secret tercatat, sesi tetap menerima tindakan setelah revoke, atau koneksi di luar jaringan uji berarti FAIL. Putus sesi, tutup lab dan catat kategori kegagalan saja. Jangan mengurangi autentikasi untuk melanjutkan. Belum ada security sign-off.
