import 'package:quail/src/native/native_encode.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/reference/reference_encoder.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/golden_case.dart';
import '../../helpers/test_files.dart';

String _describe(QrCode s) =>
    '${s.version} ${s.ecc.index} ${s.mask} ${fnv1a64(s.modules)}';

Future<void> main() async {
  await useCore();
  final lines = await readTestLines('test/goldens/encoder.txt');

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
