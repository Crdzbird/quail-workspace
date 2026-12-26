import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/api/module_shape.dart';

/// Style of a module layer. Sizes are in modules.
final class ModuleStyle with KeyedValue {
  /// Creates a style; [scale] is 0 (exclusive) to 1 and [radius] 0 to 0.5.
  const factory({ModuleShape shape, double scale, double radius}) =
      ModuleStyle._;

  const new _({
    this.shape = ModuleShape.square,
    this.scale = 1,
    this.radius = 0.25,
  });

  /// The shape.
  final ModuleShape shape;

  /// Size of per-module shapes as a fraction of a module.
  final double scale;

  /// Corner radius in modules.
  final double radius;

  @override
  Object get valueKey => (shape, scale, radius);
}
