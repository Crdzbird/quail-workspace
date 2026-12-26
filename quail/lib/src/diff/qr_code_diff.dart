import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/xray/qr_xray.dart';
import 'package:quail/src/xray/qr_xray_part.dart';

/// Which modules changed between two codes (ADR 0089), such as the first
/// and second printing of a menu.
final class QrCodeDiff {
  /// The changes from [before] to [after]. Codes of different sizes
  /// cannot be compared module by module: every module of [after] then
  /// counts as changed.
  factory of(QrCode before, QrCode after) {
    final n = after.size;
    final resized = before.size != n;
    final changed = [
      for (var y = 0; y < n; y++)
        for (var x = 0; x < n; x++)
          if (resized || before.isDark(x, y) != after.isDark(x, y))
            (x: x, y: y),
    ];
    return QrCodeDiff._(before, after, changed, resized: resized);
  }

  new _(this.before, this.after, this.changed, {required this.resized});

  /// The earlier code.
  final QrCode before;

  /// The later code.
  final QrCode after;

  /// Modules of [after] whose colour differs from [before], row by row.
  final List<({int x, int y})> changed;

  /// Whether the codes differ in size.
  final bool resized;

  /// Share of [after]'s modules that changed.
  double get share => changed.length / (after.size * after.size);

  /// Changed modules by what they are for in [after] (ADR 0088); empty
  /// when [resized].
  Map<QrXrayPart, int> get changedParts {
    if (resized) {
      return const {};
    }
    final xray = QrXray.of(after);
    final counts = <QrXrayPart, int>{};
    for (final m in changed) {
      final part = xray.partAt(m.x, m.y);
      counts[part] = (counts[part] ?? 0) + 1;
    }
    return counts;
  }
}
