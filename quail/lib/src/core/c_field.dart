import 'package:quail/src/core/c_struct.dart';
import 'package:quail/src/core/c_type.dart';

/// One field of a C struct: a scalar or a nested struct, [count] times.
final class CField {
  /// A scalar field.
  const factory(String name, CType type, {int count}) = CField._;

  /// A nested struct field.
  const factory nested(String name, CStruct struct, {int count}) =
      CField._nested;

  const new _(this.name, CType this.type, {this.count = 1}) : struct = null;

  const new _nested(this.name, CStruct this.struct, {this.count = 1})
    : type = null;

  /// The C name.
  final String name;

  /// The scalar type, or null for a nested struct.
  final CType? type;

  /// The nested struct, or null for a scalar.
  final CStruct? struct;

  /// Number of elements (1 unless it is an array).
  final int count;

  /// Size of one element on a target with [pointerSize].
  int size(int pointerSize) =>
      struct?.size(pointerSize) ?? type!.size(pointerSize);

  /// Alignment on a target with [pointerSize].
  int align(int pointerSize) =>
      struct?.align(pointerSize) ?? type!.size(pointerSize);
}
