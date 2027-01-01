"""Independent Linux v1 interoperability reference, not an Apple app test.
Only ephemeral Unix socketpairs, in-memory credentials and synthetic pixels.
Requires Python 3.13 with PSK support plus FFmpeg on PATH.
"""
from concurrent.futures import ThreadPoolExecutor
from contextlib import contextmanager
import re
import secrets
import socket
import ssl
import struct
import subprocess
import unittest
import uuid

CIPHER = "PSK-AES128-GCM-SHA256"
HEADER = struct.Struct("!BBII")
WORD = struct.Struct("!I")
CAP = 2_097_152
START = b"\0\0\0\1"


@contextmanager
def pair(mismatch=False):
    name = str(uuid.uuid4())
    key = secrets.token_bytes(32)
    other = secrets.token_bytes(32) if mismatch else key
    server = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    client = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
    # Authentication is via the one-time PSK, no certificate suites enabled.
    client.check_hostname = False
    client.verify_mode = ssl.CERT_NONE
    for ctx in (client, server):
        ctx.minimum_version = ctx.maximum_version = ssl.TLSVersion.TLSv1_2
        ctx.set_ciphers(CIPHER)
    client.set_psk_client_callback(lambda hint: (name, other))
    server.set_psk_server_callback(lambda identity: key if identity == name else b"")
    a, b = socket.socketpair()
    a.settimeout(5)
    b.settimeout(5)
    with server.wrap_socket(a, server_side=True, do_handshake_on_connect=False) as host, \
            client.wrap_socket(b, do_handshake_on_connect=False) as phone:
        with ThreadPoolExecutor(1) as pool:
            remote = pool.submit(host.do_handshake)
            phone.do_handshake()
            remote.result()
        if host.version() != "TLSv1.2" or phone.cipher()[0] != CIPHER:
            raise ValueError("unexpected TLS parameters")
        yield host, phone


def read_exact(conn, count):
    out = bytearray()
    while len(out) < count:
        chunk = conn.recv(min(count - len(out), 16384))
        if not chunk:
            raise EOFError("partial message")
        out.extend(chunk)
    return bytes(out)


def header(raw, expected, allowed):
    version, kind, seq, length = HEADER.unpack(raw)
    cap = {1: 6, 5: CAP}.get(kind, 1)
    if version != 1 or kind not in allowed or seq != expected or not 1 <= length <= cap:
        raise ValueError("rejected header")
    return kind, length


def video_packet(nals):
    def take(t):
        return next(n for n in nals if n[0] & 31 == t)
    sps, pps = take(7), take(8)
    return (struct.pack("!II", len(sps), len(pps)) + sps + pps +
            b"".join(WORD.pack(len(n)) + n for n in nals if n[0] & 31 == 5))


def annex_b(payload):
    if not 8 < len(payload) <= CAP:
        raise ValueError("frame size")
    a, b = struct.unpack_from("!II", payload)
    offset = 8+a+b
    if not (1 <= a <= 4096 and 1 <= b <= 4096 and offset+4 < len(payload)):
        raise ValueError("configuration")
    out = bytearray(START+payload[8:8+a]+START+payload[8+a:offset])
    idr = False
    while offset < len(payload):
        if offset+4 >= len(payload):
            raise ValueError("NAL prefix")
        size, = WORD.unpack_from(payload, offset)
        offset += 4
        if not size or offset+size > len(payload):
            raise ValueError("NAL size")
        idr |= (payload[offset] & 31) == 5
        out.extend(START+payload[offset:offset+size])
        offset += size
    if not idr:
        raise ValueError("no IDR")
    return out


def ffmpeg(*args, data=None):
    return subprocess.run(["ffmpeg","-loglevel","error",*args],input=data,stdout=subprocess.PIPE,
                          check=True,timeout=30).stdout


class Reference(unittest.TestCase):
    def test_wrong_session_key(self):
        with self.assertRaises(ssl.SSLError):
            with pair(mismatch=True):
                self.fail("unexpected authentication")

    def test_fragmented_hello_and_disconnect(self):
        with pair() as (host, phone):
            msg = HEADER.pack(1,1,1,6)+b"123456"
            for octet in msg:
                phone.sendall(bytes([octet]))
            self.assertEqual(header(read_exact(host,10),1,{1,4,6}), (1,6))
            self.assertEqual(read_exact(host,6), b"123456")
            host.sendall(HEADER.pack(1,2,1,1))
            host.close()
            self.assertEqual(header(read_exact(phone,10),1,{2,3,5,6}), (2,1))
            with self.assertRaises((EOFError, ConnectionError, ssl.SSLEOFError)):
                read_exact(phone,1)

    def test_headers(self):
        for raw in [(2,5,1,4),(1,0,1,1),(1,5,0,1),(1,5,2,1),(1,5,1,0),
                    (1,5,1,CAP+1),(1,1,1,6),(1,3,1,2)]:
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                header(HEADER.pack(*raw), 1, {2,3,5,6})
        with self.assertRaises(ValueError):
            header(HEADER.pack(1,4,1,1), 2, {1,4,6})

    def test_avcc_bounds(self):
        for bad in [b"",bytes(9),bytes(CAP+1),struct.pack("!II",4097,1)+bytes(4200),
                    struct.pack("!II",1,1)+b"sp"+WORD.pack(0)+b"x",
                    struct.pack("!II",1,1)+b"sp"+WORD.pack(9)+b"x",
                    struct.pack("!II",1,1)+b"sp"+WORD.pack(1)+b"\x01"]:
            with self.assertRaises(ValueError):
                annex_b(bad)

    def test_video_1080p(self):
        stream = ffmpeg("-f","lavfi","-i","testsrc2=size=1920x1080:rate=30",
                        "-frames:v","30","-threads","2","-c:v","libx264","-preset","ultrafast",
                        "-tune","zerolatency","-g","1","-x264-params","aud=1:repeat-headers=1",
                        "-b:v","12M","-f","h264","pipe:1")
        frames = []
        for n in re.split(b"\x00\x00\x00?\x01",stream):
            if not n:
                continue
            if n[0] & 31 == 9:
                frames.append([])
            frames[-1].append(n)
        self.assertEqual(len(frames),30)
        received = bytearray()
        with pair() as (host,phone), ThreadPoolExecutor(1) as pool:
            for seq, nals in enumerate(frames,1):
                packet = video_packet(nals)
                sent = pool.submit(host.sendall,HEADER.pack(1,5,seq,len(packet))+packet)
                _, length = header(read_exact(phone,10),seq,{5})
                received.extend(annex_b(read_exact(phone,length)))
                sent.result()
        def pixels(data):
            return ffmpeg("-threads","2","-f","h264","-i","pipe:0","-f","framemd5","pipe:1",data=data)
        ref = pixels(stream)
        self.assertEqual(len([line for line in ref.splitlines() if not line.startswith(b"#")]),30)
        self.assertEqual(pixels(received),ref)


if __name__ == "__main__":
    unittest.main(verbosity=2)
