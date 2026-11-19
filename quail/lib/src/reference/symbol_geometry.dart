import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/qr_tables.dart';

/// Side length in modules of a symbol of [version].
int symbolSize(int version) => version * 4 + 17;

/// Modules available for codewords and remainder bits at [version].
int numRawDataModules(int version) {
  final size = symbolSize(version);
  var result = size * size - 192 - 31 - 2 * (size - 16);
  if (version >= 2) {
    final perAxis = version ~/ 7 + 2;
    result -= 25 * (perAxis * perAxis - 3) - 10 * (perAxis - 2);
  }
  if (version >= 7) {
    result -= 36;
  }
  return result;
}

/// Data codewords available at [version] and [ecc].
int numDataCodewords(EccLevel ecc, int version) =>
    numRawDataModules(version) ~/ 8 -
    eccCodewordsPerBlock(ecc, version) * numBlocks(ecc, version);
