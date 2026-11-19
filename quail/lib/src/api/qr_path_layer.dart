import 'dart:typed_data';

import 'package:quail/src/api/layer_role.dart';

/// One filled layer of the geometry, filled with the even-odd rule.
///
/// The lists are views into the geometry's buffer: [verbs] holds
/// `PathVerb` indexes, [points] x, y pairs in units of 1/1024 module and
/// [groups] one group id per subpath (the finder index for eyes).
final class QrPathLayer {
  /// Creates a layer from views.
  const factory({
    required LayerRole role,
    required Uint8List verbs,
    required Int32List points,
    required Uint16List groups,
  }) = QrPathLayer._;

  const new _({
    required this.role,
    required this.verbs,
    required this.points,
    required this.groups,
  });

  /// The layer role.
  final LayerRole role;

  /// Verb indexes.
  final Uint8List verbs;

  /// Coordinates, x then y, in units.
  final Int32List points;

  /// Group id per subpath.
  final Uint16List groups;
}
