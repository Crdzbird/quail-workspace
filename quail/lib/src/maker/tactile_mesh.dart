import 'package:quail/src/maker/braille_cells.dart';
import 'package:quail/src/maker/grid_mesh.dart';
import 'package:quail/src/maker/seam_mesh.dart';
import 'package:quail/src/maker/stl_mesh.dart';
import 'package:quail/src/maker/tactile_layout.dart';
import 'package:quail/src/reference/qr_code.dart';

/// A closed mesh of [code] for 3D printing with [label] in braille under
/// it (ADR 0067), so blind people can find the code and know what it is.
/// The code is raised as in `codeMesh`; below it, past a clearance of
/// 9.5 mm, the label runs in Grade 1 braille (`brailleCells`) with domed
/// dots of standard size, after an orientation mark: a raised bar at the
/// left end, as tall as a braille cell, so a finger finds where the label
/// starts and which way is up. The plate widens when the label is wider
/// than the code. [quietZone] must be 1 or more; a label of letters,
/// digits and spaces must not be empty.
List<Triangle> tactileMesh(
  QrCode code,
  String label, {
  double moduleMm = 2,
  double baseMm = 2,
  double raiseMm = 1,
  int quietZone = 4,
}) {
  final cells = brailleCells(label);
  if (quietZone < 1 || cells.isEmpty) {
    throw ArgumentError('a quiet zone and a label are needed');
  }
  final side = code.size + 2 * quietZone;
  final l = tactileLayout(cells.length, side, moduleMm, quietZone);
  bool dark(int i, int j) {
    final x = i - l.codeOffset - quietZone;
    final y = side - 1 - j - quietZone;
    return x >= 0 &&
        y >= 0 &&
        x < code.size &&
        y < code.size &&
        code.modules[y * code.size + x] == 1;
  }

  bool dot(int i, int j) {
    final kind = l.labelKinds[i];
    return kind >= 0 &&
        j > 0 &&
        cells[kind ~/ 2] >> (3 * (kind % 2) + 3 - j) & 1 == 1;
  }

  final raised = baseMm + raiseMm;
  return [
    ...gridMesh(
      l.labelXs,
      l.labelYs,
      (i, j) => l.labelKinds[i] == -1 && j > 0 ? raised : baseMm,
      dot: dot,
      above: baseMm,
    ),
    ...seamMesh(l.labelXs, l.codeXs, l.labelYs.last, l.seamTop, baseMm),
    ...gridMesh(
      l.codeXs,
      l.codeYs,
      (i, j) => dark(i, j) ? raised : baseMm,
      below: baseMm,
    ),
  ];
}
