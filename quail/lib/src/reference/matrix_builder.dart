import 'dart:typed_data';

import 'package:quail/src/reference/symbol_geometry.dart';

/// A symbol under construction: module colours and function-module flags.
final class MatrixBuilder {
  /// Creates an empty, all-light matrix for [version].
  factory(int version) = MatrixBuilder._;

  new _(this.version)
    : size = symbolSize(version),
      dark = Uint8List(symbolSize(version) * symbolSize(version)),
      _function = Uint8List(symbolSize(version) * symbolSize(version));

  /// The version.
  final int version;

  /// Side length in modules.
  final int size;

  /// Module colours, 1 for dark, row-major.
  final Uint8List dark;

  final Uint8List _function;

  /// Whether the module at column [x], row [y] is dark.
  bool isDark(int x, int y) => dark[y * size + x] != 0;

  /// Whether the module at column [x], row [y] belongs to a function pattern.
  bool isFunction(int x, int y) => _function[y * size + x] != 0;

  /// Sets a data module.
  void set(int x, int y, {required bool isDark}) =>
      dark[y * size + x] = isDark ? 1 : 0;

  /// Sets a function module.
  void setFunction(int x, int y, {required bool isDark}) {
    set(x, y, isDark: isDark);
    _function[y * size + x] = 1;
  }

  /// Inverts a module.
  void flip(int x, int y) => dark[y * size + x] ^= 1;
}
