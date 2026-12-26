import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _white = Color(0xFFFFFFFF);
const _night = Color(0xFF101820);

void main() {
  test('a pale colour darkens just enough and keeps its hue', () {
    const pale = Color(0xFFFFD54F);
    expect(contrastRatio(pale, _white), lessThan(4.5));
    final fixed = fixContrast(pale, _white);
    expect(contrastRatio(fixed, _white), inInclusiveRange(4.5, 4.55));
    expect(fixed.r, greaterThan(fixed.b));
    expect(fixed.g, greaterThan(fixed.b));
    expect(
      fixContrast(const Color(0xFF22303C), _white),
      const Color(0xFF22303C),
    );
  });

  test('on a dark background a colour lightens instead', () {
    const deep = Color(0xFF3A2A60);
    final fixed = fixContrast(deep, _night, minimum: 4.5);
    expect(contrastRatio(fixed, _night), greaterThanOrEqualTo(4.5));
    expect(fixed.computeLuminance(), greaterThan(deep.computeLuminance()));
  });

  test('brushes are fixed colour by colour', () {
    const gradient = LinearGradientBrush(
      colors: [Color(0xFFFFE082), Color(0xFF1A237E)],
      begin: Alignment.topCenter,
    );
    final fixed = fixBrushContrast(gradient, _white) as LinearGradientBrush;
    expect(fixed.begin, Alignment.topCenter);
    expect(fixed.colors.last, gradient.colors.last);
    expect(
      brushContrast(fixed, const SolidBrush(_white))!.ratio,
      greaterThanOrEqualTo(3),
    );
    expect(
      (fixBrushContrast(
        const SolidBrush(Color(0xFFB0BEC5)),
        _white,
      ) as SolidBrush).color,
      isNot(const Color(0xFFB0BEC5)),
    );
    const palette = PaletteBrush([Color(0xFFFFF59D), Color(0xFF000000)]);
    expect(
      brushContrast(
        fixBrushContrast(palette, _white),
        const SolidBrush(_white),
      )!.ratio,
      greaterThanOrEqualTo(3),
    );
  });
}
