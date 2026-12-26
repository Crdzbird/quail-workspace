import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

List<String> _names(List<Enum> values) => [for (final v in values) v.name];

/// The module shader reads these as their index
/// (`shaders/quail_modules.frag`): append new values, never reorder.
void main() {
  test('effect enums keep the order the shader expects', () {
    expect(_names(QrEffectOrder.values), [
      'together',
      'reading',
      'radial',
      'linear',
      'random',
    ]);
    expect(_names(QrEffectLook.values), ['fade', 'scale', 'fadeScale']);
    expect(_names(QrEffectEasing.values), ['linear', 'smooth', 'easeOut']);
  });
}
