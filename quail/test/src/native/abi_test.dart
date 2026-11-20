import 'package:quail/quail.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:test/test.dart';

void main() {
  group('C ABI', () {
    test('reports version 0.7', () {
      expect(quailAbiVersion(), equals(0x00000007));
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
