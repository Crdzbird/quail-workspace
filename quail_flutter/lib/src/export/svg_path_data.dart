import 'package:quail/quail.dart';

String _n(int v) => v.toString();

/// The subpaths of [layer] as SVG path data, one string per subpath, in
/// units of 1/1024 module.
List<String> subpathData(QrPathLayer layer) {
  final out = <String>[];
  var current = StringBuffer();
  var p = 0;
  String pt() {
    final s = '${_n(layer.points[p])} ${_n(layer.points[p + 1])}';
    p += 2;
    return s;
  }

  for (final v in layer.verbs) {
    switch (PathVerb.values[v]) {
      case PathVerb.move:
        if (current.isNotEmpty) {
          out.add(current.toString());
          current = StringBuffer();
        }
        current.write('M${pt()}');
      case PathVerb.line:
        current.write('L${pt()}');
      case PathVerb.quad:
        current.write('Q${pt()} ${pt()}');
      case PathVerb.cubic:
        current.write('C${pt()} ${pt()} ${pt()}');
      case PathVerb.close:
        current.write('Z');
    }
  }
  if (current.isNotEmpty) {
    out.add(current.toString());
  }
  return out;
}
