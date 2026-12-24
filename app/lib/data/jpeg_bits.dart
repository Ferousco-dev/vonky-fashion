import 'dart:math';
import 'dart:typed_data';

// The standard's own tables (ITU T.81, annex K), written as hex.
const _corners =
    '000108100902030a11182019120b04050c131a21283029221b140d06070e151c'
    '232a313839322b241d160f171e252c333a3b342d261f272e353c3d362f373e3f';
const lightSteps =
    '100b0c0e0c0a100e0d0e1211101318281a181616183123251d283a333d3c3933'
    '383740485c4e404457453738506d51575f626768673e4d71797064785c656763';
const colourSteps =
    '1112121815182f1a1a2f63423842636363636363636363636363636363636363'
    '6363636363636363636363636363636363636363636363636363636363636363';
const firstCounts = '00010501010101010100000000000000';
const firstCodes = '000102030405060708090a0b';
const restCounts = '0002010303020403050504040000017d';
const restCodes =
    '01020300041105122131410613516107227114328191a1082342b1c11552d1f0'
    '2433627282090a161718191a25262728292a3435363738393a43444546474849'
    '4a535455565758595a636465666768696a737475767778797a83848586878889'
    '8a92939495969798999aa2a3a4a5a6a7a8a9aab2b3b4b5b6b7b8b9bac2c3c4c5'
    'c6c7c8c9cad2d3d4d5d6d7d8d9dae1e2e3e4e5e6e7e8e9eaf1f2f3f4f5f6f7f8'
    'f9fa';

/// Reads a table written as hex.
Uint8List hex(String text) => Uint8List.fromList([
  for (var i = 0; i < text.length; i += 2)
    int.parse(text.substring(i, i + 2), radix: 16),
]);

final _order = hex(_corners);
final _waves = Float64List.fromList([
  for (var u = 0; u < 8; u++)
    for (var x = 0; x < 8; x++)
      cos((2 * x + 1) * u * pi / 16) * (u == 0 ? sqrt1_2 : 1) / 2,
]);

/// The bits of the picture, packed as the format wants them.
class JpegBits {
  final bytes = BytesBuilder();
  final _first = _codes(firstCounts, firstCodes);
  final _rest = _codes(restCounts, restCodes);
  final _half = Float64List(64);
  final _whole = Int32List(64);
  var _held = 0, _count = 0;

  /// Each symbol's code and length, shortest first.
  static Map<int, (int, int)> _codes(String counts, String symbols) {
    final all = hex(symbols);
    final found = <int, (int, int)>{};
    var code = 0;
    for (final (i, count) in hex(counts).indexed) {
      for (var n = 0; n < count; n++) {
        found[all[found.length]] = (code++, i + 1);
      }
      code <<= 1;
    }
    return found;
  }

  void _put(int value, int length) {
    _held = (_held << length) | value;
    _count += length;
    while (_count >= 8) {
      final byte = (_held >> (_count -= 8)) & 0xff;
      bytes.addByte(byte);
      if (byte == 0xff) bytes.addByte(0);
    }
    _held &= (1 << _count) - 1;
  }

  void _number(Map<int, (int, int)> codes, int zeros, int value) {
    final length = value.abs().bitLength;
    final (code, bits) = codes[zeros << 4 | length]!;
    _put(code, bits);
    if (length > 0) _put(value < 0 ? value + (1 << length) - 1 : value, length);
  }

  /// Adds one 8 by 8 block and gives back its average, which the next block
  /// of the same layer is counted from.
  int block(Float64List from, Uint8List steps, int before) {
    for (var i = 0; i < 64; i++) {
      var sum = 0.0;
      for (var x = 0; x < 8; x++) {
        sum += from[(i & 56) + x] * _waves[(i & 7) * 8 + x];
      }
      _half[i] = sum;
    }
    for (var k = 0; k < 64; k++) {
      final spot = _order[k];
      var sum = 0.0;
      for (var y = 0; y < 8; y++) {
        sum += _half[y * 8 + (spot & 7)] * _waves[(spot >> 3) * 8 + y];
      }
      _whole[k] = (sum / steps[k]).round();
    }
    _number(_first, 0, _whole[0] - before);
    var zeros = 0;
    for (var k = 1; k < 64; k++) {
      if (_whole[k] == 0) {
        zeros++;
        continue;
      }
      for (; zeros > 15; zeros -= 16) {
        _number(_rest, 15, 0);
      }
      _number(_rest, zeros, _whole[k]);
      zeros = 0;
    }
    if (zeros > 0) _number(_rest, 0, 0);
    return _whole[0];
  }

  Uint8List finish() {
    if (_count > 0) _put((1 << (8 - _count)) - 1, 8 - _count);
    bytes.add([0xff, 0xd9]);
    return bytes.takeBytes();
  }
}
