# Wire protocol v1 · PoC privat per sesi

## Pairing

1. Start Capture hanya setelah tindakan pemilik. Host membuka NWListener port dinamis di Wi-Fi lokal saat Invite. Bonjour mengumumkan UUID acak dan _mactoslab._tcp tanpa secret. Discovery tidak memberikan trust.
2. QR lokal berisi lab1|UUID|base64 dari 32 byte acak Security.framework. Batas 60 detik sampai approval. Jangan log atau bagikan. Koneksi pertama mengonsumsi listener, termasuk bila kemudian gagal.
3. Network.framework TLS 1.2, cipher TLS_PSK_WITH_AES_128_GCM_SHA256 seperti keluarga sampel Apple. UUID sebagai PSK identity. Verifikasi cipher sesudah handshake. Tidak ada fallback plaintext atau accept-all certificate. Kegagalan ditutup. Secret unik per undangan, tidak ada auth provider. Tidak ada forward secrecy dalam suite PSK ini.
4. Phone mengirim hello dengan enam digit acak dan menampilkannya sendiri. Pemilik mencocokkan di Mac dan menekan persetujuan sebelum video. Kode ini hanya korelasi visual. Siapa pun yang memegang QR memiliki secret. Hentikan sesi jika QR terlihat pihak lain. Trust sementara hanya untuk satu koneksi ini.
5. Host menyetujui kontrol dummy secara terpisah, kemudian pengguna iPhone mengaktifkan toggle. Cabut di Mac menutup sesi. Tidak ada reuse session atau auto-reconnect. QR baru untuk setiap koneksi.

## Framing

Semua integer unsigned big-endian. Header tetap 10 byte. Versi UInt8 = 1, kind UInt8, sequence UInt32, length UInt32. Sequence terpisah per arah mulai 1, naik tepat satu, tutup sebelum wrap. Length hanya payload. Periksa batas sebelum menerima payload. Unknown version, arah tidak valid, overflow, duplikat, terputus atau pesan di luar state menutup koneksi. Tidak ada deserialisasi objek arbitrer.

| Kind | Arah | Payload |
|---|---|---|
| 1 hello | iPhone → Mac | 6 byte ASCII digit |
| 2 view | Mac → iPhone | 00, persetujuan satu sesi |
| 3 control | Mac → iPhone | 01, izin penghitung |
| 4 tap | iPhone → Mac | 01, hanya menambah satu |
| 5 frame | Mac → iPhone | Maks 2 MiB. Dua UInt32 panjang SPS dan PPS, byte SPS, PPS masing-masing 1–4096, kemudian AVCC. Setiap NAL berawalan panjang UInt32, minimal satu IDR. Dimensi 1920×1080. |
| 6 heartbeat | Dua arah | 1 byte, tanpa tindakan |

Jika Network.framework memberi status waiting karena error TLS, koneksi langsung ditutup. Setelah autentikasi, setiap waiting juga menutup sesi. Timer 1 s, timeout inactivity 8 s. Maks 100 header per interval timer lokal, 8 outstanding sends total. Tap host minimal 200 ms antaraksi, client 300 ms. Client mewajibkan layer rendering dan enqueue terakhir <500 ms. Host memeriksa preview lokal <500 ms. Stale pada iPhone ≥1 s menutup sesi. Keterlambatan jaringan bisa membuat frame lama tetap mengantre meski enqueue tampak segar. Tidak ada klik desktop sungguhan.

## Draft negosiasi untuk MVP

PoC menolak versi asing dan hanya memiliki view dan dummy control. Versi berikutnya memerlukan hello dengan range versi, device ID yang telah diverifikasi, nonce sesi baru dari mekanisme standar, display epoch, codec/profile serta himpunan capability. Gunakan irisan izin lokal, OS dan peer. Unknown capability tidak pernah mengizinkan tindakan. Ganti display membatalkan input sampai frame terkonfirmasi. Tindakan terikat host, device, akun, workspace, provider, sesi, request, scope, deadline dan status pending. Tolak request yang sudah selesai. Timeout memicu refresh, tanpa retry tindakan. Reconnect selalu re-authenticate dan view-only. Tidak ada perintah bebas, text input mentah atau approval agent di wire v1.
