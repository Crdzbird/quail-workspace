import 'dart:typed_data';

import 'package:quail/src/api/module_role.dart';
import 'package:quail/src/api/qr_roles.dart';
import 'package:quail/src/reference/qr_code.dart';

/// Sub-cells of a module that keep its own colour at each protection level
/// (ADR 0064): the centre, then the centre and its cross, then all.
bool _kept(int level, int i, int j) => switch (level) {
  0 => i == 1 && j == 1,
  1 => i == 1 || j == 1,
  _ => true,
};

/// The 3 by 3 sub-cells of [code] (1 dark) with the picture [tones] (0
/// black to 1 white, one per sub-cell) dithered into the free sub-cells by
/// Floyd and Steinberg's error diffusion. Function patterns stay solid.
Uint8List pictureCells(QrCode code, Float64List tones, int level) {
  final n = code.size;
  final side = 3 * n;
  final roles = moduleRoles(code.version);
  final cells = Uint8List(side * side);
  final fixed = Uint8List(side * side);
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      final dark = code.modules[y * n + x];
      final solid = roles.roleAt(x, y) != ModuleRole.data;
      for (var j = 0; j < 3; j++) {
        for (var i = 0; i < 3; i++) {
          if (solid || _kept(level, i, j)) {
            final at = (3 * y + j) * side + 3 * x + i;
            cells[at] = dark;
            fixed[at] = 1;
          }
        }
      }
    }
  }
  final error = Float64List.fromList(tones);
  for (var y = 0; y < side; y++) {
    for (var x = 0; x < side; x++) {
      final at = y * side + x;
      final value = fixed[at] == 1 ? 1.0 - cells[at] : error[at];
      final out = fixed[at] == 1 ? value : (value < 0.5 ? 0.0 : 1.0);
      cells[at] = out < 0.5 ? 1 : 0;
      final e = error[at] - out;
      for (final (dx, dy, w) in const [
        (1, 0, 7 / 16),
        (-1, 1, 3 / 16),
        (0, 1, 5 / 16),
        (1, 1, 1 / 16),
      ]) {
        final (nx, ny) = (x + dx, y + dy);
        if (nx >= 0 && nx < side && ny < side) {
          error[ny * side + nx] += e * w;
        }
      }
    }
  }
  return cells;
}
