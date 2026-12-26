import 'dart:typed_data';

/// PBKDF2-HMAC-SHA256 (RFC 8018) with a self-contained SHA-256.
///
/// The `crypto` package allocates per HMAC call, which makes 100k+
/// iterations take seconds on low-end phones. This version precomputes the
/// HMAC inner/outer states once, so each iteration costs two SHA-256
/// compressions on fixed buffers. Verified against RFC 7914 §11 vectors in
/// test/features/auth/pbkdf2_test.dart.
Uint8List pbkdf2HmacSha256({
  required List<int> password,
  required List<int> salt,
  required int iterations,
  required int keyLength,
}) {
  if (iterations < 1) throw ArgumentError.value(iterations, 'iterations');
  if (keyLength < 1) throw ArgumentError.value(keyLength, 'keyLength');

  // HMAC key preparation.
  var key = Uint8List.fromList(password);
  if (key.length > 64) key = _Sha256.digest(key);
  final ipad = Uint8List(64);
  final opad = Uint8List(64);
  for (var i = 0; i < 64; i++) {
    final k = i < key.length ? key[i] : 0;
    ipad[i] = k ^ 0x36;
    opad[i] = k ^ 0x5c;
  }
  final innerState = _Sha256.initialState()..also(_Sha256.compressBytes, ipad);
  final outerState = _Sha256.initialState()..also(_Sha256.compressBytes, opad);

  final blocks = (keyLength + 31) ~/ 32;
  final out = Uint8List(blocks * 32);

  // Reusable single-block message buffer for a 32-byte message after the
  // 64-byte pad: total length (64 + 32) * 8 = 768 bits.
  final w = Uint32List(64);
  final msgBlock = Uint32List(16);
  final u = Uint32List(8);
  final t = Uint32List(8);
  final state = Uint32List(8);

  for (var block = 1; block <= blocks; block++) {
    // U1 = HMAC(P, S || INT(block)) — variable-length first message.
    final first = Uint8List(salt.length + 4)
      ..setAll(0, salt)
      ..[salt.length] = (block >> 24) & 0xff
      ..[salt.length + 1] = (block >> 16) & 0xff
      ..[salt.length + 2] = (block >> 8) & 0xff
      ..[salt.length + 3] = block & 0xff;
    final innerDigest = _Sha256.finishFrom(innerState, first, 64);
    final u1 = _Sha256.finishFrom(outerState, innerDigest, 64);
    for (var i = 0; i < 8; i++) {
      u[i] = (u1[i * 4] << 24) |
          (u1[i * 4 + 1] << 16) |
          (u1[i * 4 + 2] << 8) |
          u1[i * 4 + 3];
      t[i] = u[i];
    }

    for (var iter = 1; iter < iterations; iter++) {
      // inner = SHA256(ipad || U)
      state.setAll(0, innerState);
      _fillDigestBlock(msgBlock, u);
      _Sha256.compress(state, msgBlock, w);
      // outer = SHA256(opad || inner)
      _fillDigestBlock(msgBlock, state);
      state.setAll(0, outerState);
      _Sha256.compress(state, msgBlock, w);
      for (var i = 0; i < 8; i++) {
        u[i] = state[i];
        t[i] ^= state[i];
      }
    }

    final offset = (block - 1) * 32;
    for (var i = 0; i < 8; i++) {
      out[offset + i * 4] = (t[i] >> 24) & 0xff;
      out[offset + i * 4 + 1] = (t[i] >> 16) & 0xff;
      out[offset + i * 4 + 2] = (t[i] >> 8) & 0xff;
      out[offset + i * 4 + 3] = t[i] & 0xff;
    }
  }
  return Uint8List.sublistView(out, 0, keyLength);
}

/// Puts a 32-byte digest plus SHA-256 padding for a 96-byte total message
/// into [block].
void _fillDigestBlock(Uint32List block, Uint32List digest) {
  for (var i = 0; i < 8; i++) {
    block[i] = digest[i];
  }
  block[8] = 0x80000000;
  for (var i = 9; i < 15; i++) {
    block[i] = 0;
  }
  block[15] = 768; // (64 + 32) * 8 bits
}

extension on Uint32List {
  void also(void Function(Uint32List, Uint8List) f, Uint8List data) =>
      f(this, data);
}

abstract final class _Sha256 {
  static const List<int> _k = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
    0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
    0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
    0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
    0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
    0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  static Uint32List initialState() => Uint32List.fromList(const [
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
      ]);

  static int _rotr(int x, int n) =>
      ((x >> n) | (x << (32 - n))) & 0xffffffff;

  /// One compression of a 16-word block into [h].
  static void compress(Uint32List h, Uint32List block, Uint32List w) {
    for (var i = 0; i < 16; i++) {
      w[i] = block[i];
    }
    for (var i = 16; i < 64; i++) {
      final w15 = w[i - 15];
      final w2 = w[i - 2];
      final s0 = _rotr(w15, 7) ^ _rotr(w15, 18) ^ (w15 >> 3);
      final s1 = _rotr(w2, 17) ^ _rotr(w2, 19) ^ (w2 >> 10);
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
    }
    var a = h[0], b = h[1], c = h[2], d = h[3];
    var e = h[4], f = h[5], g = h[6], hh = h[7];
    for (var i = 0; i < 64; i++) {
      final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
      final ch = (e & f) ^ ((~e & 0xffffffff) & g);
      final t1 = (hh + s1 + ch + _k[i] + w[i]) & 0xffffffff;
      final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final t2 = (s0 + maj) & 0xffffffff;
      hh = g;
      g = f;
      f = e;
      e = (d + t1) & 0xffffffff;
      d = c;
      c = b;
      b = a;
      a = (t1 + t2) & 0xffffffff;
    }
    h[0] = (h[0] + a) & 0xffffffff;
    h[1] = (h[1] + b) & 0xffffffff;
    h[2] = (h[2] + c) & 0xffffffff;
    h[3] = (h[3] + d) & 0xffffffff;
    h[4] = (h[4] + e) & 0xffffffff;
    h[5] = (h[5] + f) & 0xffffffff;
    h[6] = (h[6] + g) & 0xffffffff;
    h[7] = (h[7] + hh) & 0xffffffff;
  }

  /// Compresses a whole number of 64-byte blocks from [data] into [h].
  static void compressBytes(Uint32List h, Uint8List data) {
    final w = Uint32List(64);
    final block = Uint32List(16);
    for (var off = 0; off + 64 <= data.length; off += 64) {
      for (var i = 0; i < 16; i++) {
        final j = off + i * 4;
        block[i] =
            (data[j] << 24) | (data[j + 1] << 16) | (data[j + 2] << 8) | data[j + 3];
      }
      compress(h, block, w);
    }
  }

  /// Finishes a hash whose state [prefixState] already absorbed
  /// [prefixLength] bytes, by absorbing [tail] and padding.
  static Uint8List finishFrom(
      Uint32List prefixState, List<int> tail, int prefixLength) {
    final h = Uint32List.fromList(prefixState);
    final totalBits = (prefixLength + tail.length) * 8;
    var padLen = 64 - ((tail.length + 9) % 64);
    if (padLen == 64) padLen = 0;
    final buf = Uint8List(tail.length + 9 + padLen)..setAll(0, tail);
    buf[tail.length] = 0x80;
    final bd = ByteData.sublistView(buf);
    bd.setUint32(buf.length - 8, (totalBits ~/ 0x100000000) & 0xffffffff);
    bd.setUint32(buf.length - 4, totalBits & 0xffffffff);
    compressBytes(h, buf);
    final out = Uint8List(32);
    final od = ByteData.sublistView(out);
    for (var i = 0; i < 8; i++) {
      od.setUint32(i * 4, h[i]);
    }
    return out;
  }

  static Uint8List digest(List<int> data) =>
      finishFrom(initialState(), data, 0);
}
