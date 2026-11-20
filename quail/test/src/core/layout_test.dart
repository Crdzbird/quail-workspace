@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:quail/src/core/c_struct.dart';
import 'package:quail/src/core/structs_export.dart';
import 'package:quail/src/core/structs_read.dart';
import 'package:quail/src/core/structs_style.dart';
import 'package:test/test.dart';

const List<CStruct> _structs = [
  moduleStyleStruct,
  eyeStyleStruct,
  geometryOptionsStruct,
  logoOptionsStruct,
  logoResultStruct,
  envelopeInputStruct,
  rgbaStruct,
  exportOptionsStruct,
  encodeOptionsStruct,
  encodeInfoStruct,
  checkStruct,
  analysisStruct,
  frameStruct,
  readOptionsStruct,
  qualityStruct,
];

void _matches(String file, int pointerSize) {
  final c = jsonDecode(
    File('test/fixtures/layout/$file').readAsStringSync(),
  ) as Map<String, Object?>;
  expect(
    _structs.map((s) => s.name).toSet(),
    c.keys.toSet(),
    reason: 'every C struct has a Dart layout',
  );
  for (final s in _structs) {
    final expected = c[s.name]! as Map<String, Object?>;
    final fields = expected['fields']! as Map<String, Object?>;
    expect(s.size(pointerSize), expected['size'], reason: s.name);
    expect(s.fields.map((f) => f.name).toList(), fields.keys.toList());
    for (final MapEntry(:key, :value) in fields.entries) {
      expect(s.offset(key, pointerSize), value, reason: '${s.name}.$key');
    }
  }
}

void main() {
  test('layouts match the C compiler on 64-bit targets', () {
    _matches('c_layout_64.json', 8);
  });

  test('layouts match Emscripten on wasm32', () {
    _matches('c_layout_wasm32.json', 4);
  });
}
