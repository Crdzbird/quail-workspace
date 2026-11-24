import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final RegExp _header = RegExp(r'^\w+ (\w+)\(.*\) \{$');

/// The functions of a GLSL source by name, each with its body's lines.
Map<String, List<String>> _functions(List<String> lines) {
  final out = <String, List<String>>{};
  String? name;
  for (final line in lines) {
    final match = _header.firstMatch(line);
    if (match != null) {
      name = match.group(1);
      out[name!] = [];
      continue;
    }
    if (line == '}') {
      name = null;
      continue;
    }
    if (name != null) {
      out[name]!.add(line);
    }
  }
  return out;
}

int _returns(List<String> body) =>
    body.where((l) => RegExp(r'\breturn\b').hasMatch(l)).length;

void main() {
  final source = File('shaders/quail_modules.frag').readAsLinesSync();
  final functions = _functions(source);

  test('the module shader has its functions', () {
    expect(
      functions.keys,
      containsAll(['farthestCorner', 'delayOf', 'ease', 'shapeDistance']),
    );
    expect(functions, contains('main'));
  });

  test('every shader function returns once, main never', () {
    for (final MapEntry(:key, :value) in functions.entries) {
      expect(_returns(value), key == 'main' ? 0 : 1, reason: key);
    }
  });

  test('main samples its texture outside any branch', () {
    final body = functions['main']!;
    final sample = body.indexWhere((l) => l.contains('texture('));
    expect(sample, isNonNegative);
    expect(body.take(sample).where((l) => l.contains('{')), isEmpty);
  });
}
