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
    bool nonZero,
    bool palette,
  }) = QrPathLayer._;

  const new _({
    required this.role,
    required this.verbs,
    required this.points,
    required this.groups,
    this.nonZero = false,
    this.palette = false,
  });

  /// The layer role.
  final LayerRole role;

  /// Verb indexes.
  final Uint8List verbs;

  /// Coordinates, x then y, in units.
  final Int32List points;

  /// Group id per subpath.
  final Uint16List groups;

  /// Filled with the non-zero winding rule instead of even-odd (ADR 0025):
  /// its clockwise subpaths overlap and form their union, as in chains.
  final bool nonZero;

  /// Each group id is a palette slot (ADR 0025): a palette colours subpath
  /// i with entry `groups[i] % length`.
  final bool palette;
}
