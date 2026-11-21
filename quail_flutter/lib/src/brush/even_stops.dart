import 'dart:ui';

/// [stops], or evenly spaced stops for [colors] when null, as
/// `dart:ui` gradients need them for more than two colours.
List<double>? evenStops(List<Color> colors, List<double>? stops) {
  if (stops != null || colors.length <= 2) {
    return stops;
  }
  final last = colors.length - 1;
  return [for (var i = 0; i <= last; i++) i / last];
}
