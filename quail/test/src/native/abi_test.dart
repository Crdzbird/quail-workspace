import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/native/abi.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  group('C ABI', () {
    test('reports version 0.17', () {
      expect(quailAbiVersion(), equals(0x00000011));
    });

    test('is compatible with these bindings', () {
      expect(quailAbiCompatible(), isTrue);
      expect(quailAbiMajor, equals(0));
    });

    test('rejects a library with another major version', () {
      expect(() => checkAbi(0x00010000), throwsStateError);
      expect(() => checkAbi(quailAbiVersion()), returnsNormally);
    });

    test('is built with the reader by default', () {
      expect(quailHasReader(), isTrue);
    });
  });
}
