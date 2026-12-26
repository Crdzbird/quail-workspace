import 'package:quail_trust/src/copy_layout.dart';
import 'package:quail_trust/src/qr_copy_code.dart';

/// [text] as a level H code with a copy detection patch (ADR 0079): a
/// centre square of [box] modules (odd) cleared through the logo solver,
/// within half of each block's correction, and filled with noise cells
/// seeded from [secret] and the text, [cellsPerModule] across a module.
/// The version is the smallest from the payload's own where the square
/// fits. `checkCopy` with the same secret tells an original print from a
/// copy.
///
/// Throws an [ArgumentError] when [box] is even or fits no version.
QrCopyCode copyProtect(
  String text,
  List<int> secret, {
  int box = 7,
  int cellsPerModule = 4,
}) {
  if (box.isEven || box < 1) {
    throw ArgumentError.value(box, 'box', 'must be odd and positive');
  }
  return copyLayout(text, secret, box, cellsPerModule) ??
      (throw ArgumentError.value(box, 'box', 'fits no version'));
}
