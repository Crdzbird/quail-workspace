@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('every exported C function has a Dart binding', () {
    final header = File('src/c_api/quail.h').readAsStringSync();
    final exported = RegExp(r'QR_API[^;(]*\b(qr_\w+)\(')
        .allMatches(header)
        .map((m) => m.group(1)!)
        .toSet();
    final bound = <String>{};
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is File && file.path.endsWith('.dart')) {
        bound.addAll(
          RegExp(r"symbol: '(qr_\w+)'")
              .allMatches(file.readAsStringSync())
              .map((m) => m.group(1)!),
        );
      }
    }
    expect(exported, hasLength(greaterThan(10)));
    expect(bound, exported);
  });
}
