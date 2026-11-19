import 'package:quail/quail.dart';
import 'package:test/test.dart';

void main() {
  group('C ABI', () {
    test('reports version 0.2', () {
      expect(quailAbiVersion(), equals(0x00000002));
    });

    test('is compatible with these bindings', () {
      expect(quailAbiCompatible(), isTrue);
      expect(quailAbiMajor, equals(0));
    });

    test('is built with the reader by default', () {
      expect(quailHasReader(), isTrue);
    });
  });
}
