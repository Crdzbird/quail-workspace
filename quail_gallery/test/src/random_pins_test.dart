import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/random/random_pins.dart';

void main() {
  test('a pattern pin limits the options and shows in the Dart call', () {
    const pins = (
      safety: QrRandomSafety.scannable,
      shape: null,
      frame: null,
      outline: null,
      decoration: null,
      mode: null,
      pattern: QrPatternStyle.spiral,
    );
    expect(optionsOf(pins).patterns, [QrPatternStyle.spiral]);
    expect(
      snippetOf('x', 1, pins, logo: false),
      contains('patterns: [QrPatternStyle.spiral]'),
    );
    final look = 'x'.randomLook(seed: 1, options: optionsOf(pins));
    expect(look.style.pattern?.style, QrPatternStyle.spiral);
  });
}
