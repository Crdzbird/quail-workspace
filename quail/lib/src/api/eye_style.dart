import 'package:quail/src/api/corner_radii.dart';
import 'package:quail/src/api/eye_shape.dart';
import 'package:quail/src/api/keyed_value.dart';

/// Style of a finder or alignment frame or ball.
final class EyeStyle with KeyedValue {
  /// Creates a style; [radii] apply to [EyeShape.rounded].
  const factory({EyeShape shape, CornerRadii radii, bool mirror}) = EyeStyle._;

  const new _({
    this.shape = EyeShape.square,
    this.radii = const CornerRadii(),
    this.mirror = true,
  });

  /// The shape.
  final EyeShape shape;

  /// Corner radii for [EyeShape.rounded].
  final CornerRadii radii;

  /// Whether other finders get mirrored radii, pointing to the centre.
  final bool mirror;

  @override
  Object get valueKey => (shape, radii, mirror);
}
