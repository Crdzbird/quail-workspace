import 'dart:math';

import 'package:quail/src/native/native_encode.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/eci_policy.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/reference/reference_encoder.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/random_payload.dart';

Object _run(QrCode Function() encode) {
  try {
    return encode();
  } on EncodeException catch (e) {
    return e;
  }
}

void _expectSame(Object reference, Object native, String context) {
  if (reference is EncodeException) {
    expect(native, isA<EncodeException>(), reason: context);
    final n = native as EncodeException;
    expect(
      (n.code, n.requiredBits, n.capacityBits),
      (reference.code, reference.requiredBits, reference.capacityBits),
      reason: context,
    );
    return;
  }
  final r = reference as QrCode;
  expect(native, isA<QrCode>(), reason: context);
  final n = native as QrCode;
  expect(
    (n.version, n.ecc, n.mask),
    (r.version, r.ecc, r.mask),
    reason: context,
  );
  expect(n.modules, r.modules, reason: context);
}

Future<void> main() async {
  await useCore();
  test('reference encoder matches the C++ core byte for byte', () {
    final rng = Random(0x51554149);
    final count = iterations(1500);
    for (var i = 0; i < count; i++) {
      final kind = PayloadKind.values[rng.nextInt(PayloadKind.values.length)];
      final payload = randomPayload(rng, kind, rng.nextInt(400));
      final options = EncodeOptions(
        ecc: EccLevel.values[rng.nextInt(4)],
        minVersion: 1 + rng.nextInt(40),
        mask: rng.nextInt(9) - 1,
        boostEcc: rng.nextBool(),
        eci: EciPolicy.values[rng.nextInt(3)],
      );
      final binary = kind == PayloadKind.binary;
      final reference = _run(
        () => binary
            ? encodeBinary(payload, options)
            : encodeUtf8(payload, options),
      );
      final native = _run(() => nativeEncode(payload, options, binary: binary));
      _expectSame(reference, native, 'iteration $i kind $kind');
    }
  });
}
