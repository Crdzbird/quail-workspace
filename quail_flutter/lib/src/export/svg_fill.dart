import 'package:flutter/painting.dart';
import 'package:quail_flutter/src/brush/even_stops.dart';
import 'package:quail_flutter/src/brush/linear_gradient_brush.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/radial_gradient_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

String _opacity(Color c, String attribute) =>
    c.a >= 1 ? '' : ' $attribute="${c.a.toStringAsFixed(3)}"';

String _stop(double at, Color c) =>
    '<stop offset="$at" stop-color="${_hex(c)}"'
    '${_opacity(c, 'stop-opacity')}/>';

String _stops(List<Color> colors, List<double>? stops) {
  final last = colors.length < 2 ? 1 : colors.length - 1;
  final at =
      evenStops(colors, stops) ?? [for (var i = 0; i <= last; i++) i / last];
  return [for (var i = 0; i < colors.length; i++) _stop(at[i], colors[i])]
      .join();
}

/// The SVG fill attributes of [brush] over [bounds] (ADR 0051), and the
/// gradient definition [id] it refers to, if any. Solid, linear and radial
/// brushes are exact; others use their first colour.
(String attributes, String? definition) svgFill(
  QrBrush brush,
  Rect bounds,
  String id,
) {
  switch (brush) {
    case LinearGradientBrush(:final colors, :final stops, :final begin):
      final a = begin.withinRect(bounds);
      final b = brush.end.withinRect(bounds);
      return (
        'fill="url(#$id)"',
        '<linearGradient id="$id" gradientUnits="userSpaceOnUse" '
            'x1="${a.dx}" y1="${a.dy}" x2="${b.dx}" y2="${b.dy}">'
            '${_stops(colors, stops)}</linearGradient>',
      );
    case RadialGradientBrush(:final colors, :final stops, :final center):
      final c = center.withinRect(bounds);
      return (
        'fill="url(#$id)"',
        '<radialGradient id="$id" gradientUnits="userSpaceOnUse" '
            'cx="${c.dx}" cy="${c.dy}" '
            'r="${brush.radius * bounds.shortestSide}">'
            '${_stops(colors, stops)}</radialGradient>',
      );
    case SolidBrush(:final color):
      return ('fill="${_hex(color)}"${_opacity(color, 'fill-opacity')}', null);
    default:
      final c = brush.colors.isEmpty
          ? const Color(0xFF000000)
          : brush.colors.first;
      return ('fill="${_hex(c)}"${_opacity(c, 'fill-opacity')}', null);
  }
}
