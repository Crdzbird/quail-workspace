import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/api/qr_logo.dart';

/// The values that decide whether two [QrLogo]s are equal.
Object qrLogoKey(QrLogo l) => (
  l.share,
  l.width,
  l.height,
  l.shape,
  l.cornerRadius,
  l.padding,
  l.centerX,
  l.centerY,
  l.budget,
  l.keepAlignment,
  l.artwork,
);

/// Equality of [QrLogo] by every field.
mixin QrLogoValue on KeyedValue {
  @override
  Object get valueKey => qrLogoKey(this as QrLogo);
}
