import 'package:meta/meta.dart';

/// Value equality from one key: two objects of the same type are equal when
/// their [valueKey]s are.
@immutable
mixin KeyedValue {
  /// The values that decide equality.
  @protected
  Object get valueKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other.runtimeType == runtimeType &&
          other is KeyedValue &&
          other.valueKey == valueKey);

  @override
  int get hashCode => valueKey.hashCode;
}
