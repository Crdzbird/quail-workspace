import 'package:quail/src/api/eye_shape.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/style_types.dart';

String _module(ModuleStyle m) => '${m.shape.name} at scale ${m.scale}';

String _eye(EyeStyle e) => switch (e.shape) {
  EyeShape.rounded when e.radii.values.every((r) => r == 0) => 'square',
  EyeShape.rounded => 'rounded ${e.radii.values.join('/')}',
  _ => e.shape.name,
};

String _part(String name, String from, String to) =>
    from == to ? '' : '$name: $from to $to';

/// The parts that differ between [from] and [to], in words.
String styleChangeText(QrStyle from, QrStyle to) => [
  _part('quiet zone', '${from.quietZone}', '${to.quietZone}'),
  _part('data modules', _module(from.data), _module(to.data)),
  _part('timing modules', _module(from.timing), _module(to.timing)),
  _part('finder frame', _eye(from.finderFrame), _eye(to.finderFrame)),
  _part('finder ball', _eye(from.finderBall), _eye(to.finderBall)),
  _part('alignment frame', _eye(from.alignmentFrame), _eye(to.alignmentFrame)),
  _part('alignment ball', _eye(from.alignmentBall), _eye(to.alignmentBall)),
  if (from.pattern != to.pattern && to.pattern == null) 'pattern removed',
  if (from.pattern != to.pattern && to.pattern != null)
    'pattern settings to defaults',
].where((s) => s.isNotEmpty).join('; ');

/// How [to] differs from [from] in size and budget, in words.
String logoChangeText(QrLogo from, QrLogo to) =>
    'logo: ${from.width.toStringAsFixed(1)} to '
    '${to.width.toStringAsFixed(1)} modules wide, budget ${to.budget}';
