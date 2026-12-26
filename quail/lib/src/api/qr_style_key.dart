import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/api/qr_style.dart';

/// The values that decide whether two [QrStyle]s are equal.
Object qrStyleKey(QrStyle s) => (
  s.quietZone,
  s.data,
  s.timingAsData,
  s.timing,
  s.finderFrame,
  s.finderBall,
  s.alignmentFrame,
  s.alignmentBall,
  s.silhouette,
  s.silhouetteFit,
  s.outerPadding,
  s.decorationSeed,
  s.decoration,
  s.ringBand,
  s.paletteSize,
  s.paletteSeed,
  s.pattern,
);

/// Equality of [QrStyle] by every field.
mixin QrStyleValue on KeyedValue {
  @override
  Object get valueKey => qrStyleKey(this as QrStyle);
}
