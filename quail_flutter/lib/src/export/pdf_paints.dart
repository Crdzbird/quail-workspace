import 'package:flutter/painting.dart';
import 'package:quail_flutter/src/brush/even_stops.dart';
import 'package:quail_flutter/src/brush/linear_gradient_brush.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/radial_gradient_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/export/pdf_objects.dart';

String _rgb(Color c) =>
    '${c.r.toStringAsFixed(3)} ${c.g.toStringAsFixed(3)} '
    '${c.b.toStringAsFixed(3)}';

/// Fill colours and gradient patterns of one PDF page (ADR 0051): solid
/// colours are exact, linear and radial gradients become shading patterns,
/// other brushes use their first colour. Alpha is ignored.
final class PdfPaints {
  /// Paints into [objects], with patterns drawn through [matrix], the page
  /// transform.
  factory(PdfObjects objects, String matrix) = PdfPaints._;

  new _(this.objects, this.matrix);

  /// Where pattern objects go.
  final PdfObjects objects;

  /// The pattern matrix, the page's unit to point transform.
  final String matrix;

  final List<String> _patterns = [];

  /// The page's pattern resources.
  String get resources => _patterns.join(' ');

  String _function(List<Color> colors, List<double>? stops) {
    final last = colors.length - 1;
    final at =
        evenStops(colors, stops) ?? [for (var i = 0; i <= last; i++) i / last];
    String pair(int i) =>
        '<< /FunctionType 2 /Domain [0 1] /C0 [${_rgb(colors[i])}] '
        '/C1 [${_rgb(colors[i + 1])}] /N 1 >>';
    if (colors.length == 2) {
      return pair(0);
    }
    return '<< /FunctionType 3 /Domain [${at.first} ${at.last}] '
        '/Functions [${[for (var i = 0; i < last; i++) pair(i)].join(' ')}] '
        '/Bounds [${at.sublist(1, last).join(' ')}] '
        '/Encode [${List.filled(last, '0 1').join(' ')}] >>';
  }

  String _pattern(String shading) {
    final n = objects.add(
      '<< /PatternType 2 /Matrix [$matrix] /Shading $shading >>',
    );
    _patterns.add('/P$n $n 0 R');
    return '/Pattern cs /P$n scn';
  }

  final Map<QrBrush, String> _fills = {};

  /// The operator that sets the fill to [brush] over [bounds] (units).
  String fill(QrBrush brush, Rect bounds) =>
      _fills[brush] ??= _fill(brush, bounds);

  String _fill(QrBrush brush, Rect bounds) => switch (brush) {
    SolidBrush(:final color) => '${_rgb(color)} rg',
    LinearGradientBrush(:final colors, :final stops) when colors.length > 1 =>
      _pattern(
        '<< /ShadingType 2 /ColorSpace /DeviceRGB /Extend [true true] '
        '/Coords [${_point(brush.begin, bounds)} ${_point(brush.end, bounds)}] '
        '/Function ${_function(colors, stops)} >>',
      ),
    RadialGradientBrush(:final colors, :final stops) when colors.length > 1 =>
      _pattern(
        '<< /ShadingType 3 /ColorSpace /DeviceRGB /Extend [true true] '
        '/Coords [${_point(brush.center, bounds)} 0 '
        '${_point(brush.center, bounds)} '
        '${brush.radius * bounds.shortestSide}] '
        '/Function ${_function(colors, stops)} >>',
      ),
    _ => '${_rgb(brush.colors.firstOrNull ?? const Color(0xFF000000))} rg',
  };
}

String _point(Alignment a, Rect bounds) {
  final o = a.withinRect(bounds);
  return '${o.dx} ${o.dy}';
}
