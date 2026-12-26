import 'dart:convert';
import 'dart:io';

import 'package:quail/src/api/eye_shape.dart';
import 'package:quail/src/api/module_shape.dart';
import 'package:quail/src/core/c_struct.dart';
import 'package:quail/src/core/structs_export.dart';
import 'package:quail/src/core/structs_style.dart';

const int _wasm32 = 4;

Map<String, int> _flat(CStruct s, [String prefix = '', int base = 0]) => {
  for (final f in s.fields) ...{
    '$prefix${f.name}': base + s.offset(f.name, _wasm32),
    if (f.struct case final nested?)
      ..._flat(nested, '$prefix${f.name}.', base + s.offset(f.name, _wasm32)),
  },
};

/// Writes the wasm32 struct layouts and shape names quail-element needs
/// (ADR 0061) as an ES module to standard output.
void main() {
  final layouts = {
    for (final s in [
      encodeOptionsStruct,
      encodeInfoStruct,
      geometryOptionsStruct,
      exportOptionsStruct,
    ])
      s.name: {'size': s.size(_wasm32), 'fields': _flat(s)},
  };
  const json = JsonEncoder.withIndent('  ');
  stdout
    ..writeln('export const layouts = ${json.convert(layouts)};')
    ..writeln(
      'export const moduleShapes = '
      '${jsonEncode([for (final v in ModuleShape.values) v.name])};',
    )
    ..writeln(
      'export const eyeShapes = '
      '${jsonEncode([for (final v in EyeShape.values) v.name])};',
    );
}
