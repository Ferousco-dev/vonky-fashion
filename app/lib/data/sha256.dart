import 'dart:io';
import 'dart:typed_data';

/// The SHA-256 fingerprint of a file, as 64 small hex letters. Written here
/// (FIPS 180-4) so checking a package needs no extra package.
String sha256OfFile(String path) {
  final file = File(path).openSync();
  final sum = Sha256();
  try {
    for (;;) {
      final part = file.readSync(1 << 16);
      if (part.isEmpty) break;
      sum.add(part);
    }
  } finally {
    file.closeSync();
  }
  return sum.hex();
}

class Sha256 {
  static final _k = Uint32List.fromList([
    for (var i = 0; i < _kHex.length; i += 8)
      int.parse(_kHex.substring(i, i + 8), radix: 16),
  ]);
  static const _kHex =
      '428a2f9871374491b5c0fbcfe9b5dba53956c25b59f111f1923f82a4ab1c5ed5'
      'd807aa9812835b01243185be550c7dc372be5d7480deb1fe9bdc06a7c19bf174'
      'e49b69c1efbe47860fc19dc6240ca1cc2de92c6f4a7484aa5cb0a9dc76f988da'
      '983e5152a831c66db00327c8bf597fc7c6e00bf3d5a7914706ca635114292967'
      '27b70a852e1b21384d2c6dfc53380d13650a7354766a0abb81c2c92e92722c85'
      'a2bfe8a1a81a664bc24b8b70c76c51a3d192e819d6990624f40e3585106aa070'
      '19a4c1161e376c082748774c34b0bcb5391c0cb34ed8aa4a5b9cca4f682e6ff3'
      '748f82ee78a5636f84c878148cc7020890befffaa4506cebbef9a3f7c67178f2';

  final _h = Uint32List.fromList(const [
    0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, //
    0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
  ]);
  final _block = Uint8List(64);
  final _w = Uint32List(64);
  var _fill = 0, _length = 0;

  static int _turn(int x, int by) =>
      ((x >> by) | (x << (32 - by))) & 0xffffffff;

  void add(List<int> bytes) {
    _length += bytes.length;
    for (final byte in bytes) {
      _block[_fill++] = byte;
      if (_fill == 64) _crunch();
    }
  }

  void _crunch() {
    _fill = 0;
    final w = _w;
    for (var i = 0; i < 16; i++) {
      final at = i * 4;
      w[i] =
          _block[at] << 24 |
          _block[at + 1] << 16 |
          _block[at + 2] << 8 |
          _block[at + 3];
    }
    for (var i = 16; i < 64; i++) {
      final a = w[i - 15], b = w[i - 2];
      w[i] =
          w[i - 16] +
          (_turn(a, 7) ^ _turn(a, 18) ^ (a >> 3)) +
          w[i - 7] +
          (_turn(b, 17) ^ _turn(b, 19) ^ (b >> 10));
    }
    final v = Uint32List.fromList(_h);
    for (var i = 0; i < 64; i++) {
      final e = v[4], a = v[0];
      final one =
          v[7] +
          (_turn(e, 6) ^ _turn(e, 11) ^ _turn(e, 25)) +
          ((e & v[5]) ^ (~e & 0xffffffff & v[6])) +
          _k[i] +
          w[i];
      final two =
          (_turn(a, 2) ^ _turn(a, 13) ^ _turn(a, 22)) +
          ((a & v[1]) ^ (a & v[2]) ^ (v[1] & v[2]));
      v.setRange(1, 8, v);
      v[4] += one;
      v[0] = one + two;
    }
    for (var i = 0; i < 8; i++) {
      _h[i] += v[i];
    }
  }

  /// Finishes the sum. Nothing more may be added after this.
  String hex() {
    final bits = _length * 8;
    add(const [0x80]);
    while (_fill != 56) {
      add(const [0]);
    }
    add([for (var shift = 56; shift >= 0; shift -= 8) (bits >> shift) & 0xff]);
    return [
      for (final part in _h) part.toRadixString(16).padLeft(8, '0'),
    ].join();
  }
}
