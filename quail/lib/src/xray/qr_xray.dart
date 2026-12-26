import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/reference/qr_tables.dart';
import 'package:quail/src/reference/symbol_geometry.dart';
import 'package:quail/src/xray/qr_xray_part.dart';
import 'package:quail/src/xray/xray_layers.dart';

/// The structure of a code, module by module, for an annotated X-ray
/// picture (ADR 0088): finder, separator, timing and alignment patterns,
/// format and version information, data and error correction codewords
/// with their blocks and placement order, remainder bits and the mask.
final class QrXray {
  /// The X-ray of [code].
  factory of(QrCode code) => QrXray._(code, xrayLayers(code));

  new _(this.code, this._layers);

  /// The code.
  final QrCode code;

  final XrayLayers _layers;

  /// Side length in modules.
  int get size => code.size;

  int _i(int x, int y) => y * code.size + x;

  /// What the module at column [x], row [y] is for.
  QrXrayPart partAt(int x, int y) => QrXrayPart.values[_layers.parts[_i(x, y)]];

  /// The codeword the module carries, numbered in placement order (data
  /// codewords first, interleaved by block, then error correction), or -1.
  int codewordAt(int x, int y) => _layers.codewords[_i(x, y)];

  /// The error correction block of the module's codeword, or -1.
  int blockAt(int x, int y) => _layers.blocks[_i(x, y)];

  /// The bit of the codeword the module carries, 7 the most significant.
  int bitAt(int x, int y) => _layers.bits[_i(x, y)];

  /// Whether the mask pattern inverted the module.
  bool maskedAt(int x, int y) => _layers.masked[_i(x, y)] != 0;

  /// Modules of [part].
  int count(QrXrayPart part) =>
      _layers.parts.where((p) => p == part.index).length;

  /// Data codewords (ISO/IEC 18004:2015 Table 9).
  int get dataCodewords => numDataCodewords(code.ecc, code.version);

  /// Codewords of data and error correction together.
  int get totalCodewords => numRawDataModules(code.version) ~/ 8;

  /// Error correction codewords.
  int get eccCodewords => totalCodewords - dataCodewords;

  /// Error correction blocks.
  int get blockCount => numBlocks(code.ecc, code.version);

  /// The centre of codeword [index]'s modules, in modules, for drawing
  /// the placement order.
  ({double x, double y}) codewordCentre(int index) {
    var (sx, sy, n) = (0.0, 0.0, 0);
    for (var i = 0; i < _layers.codewords.length; i++) {
      if (_layers.codewords[i] == index) {
        (sx, sy, n) = (sx + i % size + 0.5, sy + i ~/ size + 0.5, n + 1);
      }
    }
    return n == 0 ? (x: 0, y: 0) : (x: sx / n, y: sy / n);
  }
}
