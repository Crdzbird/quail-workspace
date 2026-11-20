import 'package:quail/src/core/c_field.dart';

/// A C struct of the core's ABI, laid out by the C rules for a target's
/// pointer size, so one description serves 64-bit native code and wasm32
/// (ADR 0023). Checked against `offsetof` by the layout tests.
final class CStruct {
  /// Describes the struct [name] with [fields] in declaration order.
  const factory(String name, List<CField> fields) = CStruct._;

  const new _(this.name, this.fields);

  /// The C name.
  final String name;

  /// The fields in declaration order.
  final List<CField> fields;

  static int _up(int value, int align) => (value + align - 1) ~/ align * align;

  /// The field called [name].
  CField field(String name) => fields.firstWhere(
    (f) => f.name == name,
    orElse: () =>
        throw ArgumentError.value(name, 'field', 'not in ${this.name}'),
  );

  /// Whether the struct has a field called [name].
  bool has(String name) => fields.any((f) => f.name == name);

  /// Alignment on a target with [pointerSize].
  int align(int pointerSize) => fields.fold(
    1,
    (a, f) => f.align(pointerSize) > a ? f.align(pointerSize) : a,
  );

  /// Offset of [name] on a target with [pointerSize].
  int offset(String name, int pointerSize) {
    var at = 0;
    for (final f in fields) {
      at = _up(at, f.align(pointerSize));
      if (f.name == name) {
        return at;
      }
      at += f.size(pointerSize) * f.count;
    }
    throw ArgumentError.value(name, 'field', 'not in ${this.name}');
  }

  /// Size on a target with [pointerSize].
  int size(int pointerSize) {
    var at = 0;
    for (final f in fields) {
      at = _up(at, f.align(pointerSize)) + f.size(pointerSize) * f.count;
    }
    return _up(at, align(pointerSize));
  }
}
