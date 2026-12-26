import 'package:quail/quail.dart';
import 'package:test/test.dart';

List<String> _names(List<Enum> values) => [for (final v in values) v.name];

/// These enums reach the C core as their index (`quail.h`), so their order is
/// part of the C ABI: append new values, never reorder (ADR 0032).
void main() {
  test('enums sent to the core by index keep their order', () {
    final expected = <List<Enum>, List<String>>{
      LayerRole.values: [
        'data',
        'timing',
        'finderFrame',
        'finderBall',
        'alignmentFrame',
        'alignmentBall',
        'decoration',
        'outline',
        'decorationEdge',
      ],
      LogoShape.values: ['rect', 'roundedRect', 'circle'],
      EccLevel.values: ['low', 'medium', 'quartile', 'high'],
      ModuleShape.values: [
        'square',
        'rounded',
        'circle',
        'diamond',
        'connected',
        'liquid',
        'barsHorizontal',
        'barsVertical',
        'chain',
        'chainFull',
      ],
      EyeShape.values: [
        'square',
        'rounded',
        'circle',
        'diamond',
        'asData',
        'squircle',
        'flower',
        'petals',
        'dotted',
      ],
      SilhouetteKind.values: [
        'square',
        'circle',
        'roundedSquare',
        'squircle',
        'polygon',
      ],
      SilhouetteFit.values: ['symbol', 'quietZone', 'seamless'],
      SilhouettePlacement.values: ['centre', 'widest'],
      DecorationPattern.values: ['modules', 'rings'],
      QrPatternStyle.values: [
        'spiral',
        'concentric',
        'waveLines',
        'rosette',
        'mandala',
        'opArt',
        'halftone',
      ],
      QrPixelFormat.values: ['gray8', 'rgba8888', 'bgra8888'],
      QrBinarizer.values: [
        'localAverage',
        'globalHistogram',
        'fixedThreshold',
        'boolCast',
      ],
      EciPolicy.values: ['auto', 'always', 'never'],
      QrEnvelopeViolation.values: [
        'dataShape',
        'timingShape',
        'finderShape',
        'alignmentShape',
        'quietZone',
        'logo',
        'contrast',
        'modulePixels',
        'inverted',
        'unmeasuredBrush',
      ],
      LogoVerdict.values: ['fits', 'touchesFunctionPatterns', 'exceedsBudget'],
    };
    for (final MapEntry(:key, :value) in expected.entries) {
      expect(_names(key), value, reason: key.first.runtimeType.toString());
    }
  });
}
