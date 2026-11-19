import 'dart:io';

import 'package:quail/src/native/native_encode.dart';
import 'package:quail/src/reference/qr_symbol.dart';
import 'package:quail/src/reference/reference_encoder.dart';
import 'package:test/test.dart';

import '../../helpers/golden_case.dart';

String _describe(QrSymbol s) =>
    '${s.version} ${s.ecc.index} ${s.mask} ${fnv1a64(s.modules)}';

void main() {
  final lines = File('test/goldens/encoder.txt')
      .readAsLinesSync()
      .where((l) => l.isNotEmpty)
      .toList();

  test('golden file is not empty', () => expect(lines, hasLength(181)));

  for (final (index, line) in lines.indexed) {
    final golden = parseGolden(line);
    test('golden $index matches in the C++ core and the reference', () {
      final native = nativeEncode(
        golden.payload,
        golden.options,
        binary: golden.binary,
      );
      final reference = golden.binary
          ? encodeBinary(golden.payload, golden.options)
          : encodeUtf8(golden.payload, golden.options);
      expect(_describe(native), golden.expected);
      expect(_describe(reference), golden.expected);
    });
  }
}
