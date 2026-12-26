import 'package:meta/meta.dart';
import 'package:quail/src/craft/qr_brick_part.dart';

/// A code built from black and white plates on a square baseplate (ADR
/// 0080): one stud per module, quiet zone included. Make one with
/// `brickPlan`.
@immutable
final class QrBrickPlan {
  /// Creates a plan.
  const factory({required int side, required List<QrBrickPart> parts}) =
      QrBrickPlan._;

  const new _({required this.side, required this.parts});

  /// The distance between stud centres, 8 mm.
  static const double studMm = 8;

  /// The baseplate's side in studs.
  final int side;

  /// The plates, row by row from the top left.
  final List<QrBrickPart> parts;

  /// The finished side in millimetres.
  double get sideMm => side * studMm;

  /// The parts list: how many plates of each colour and size, dark
  /// first, then larger plates first.
  List<({bool dark, String size, int count})> get partsList {
    final counts = <(bool, String), int>{};
    for (final p in parts) {
      counts[(p.dark, p.size)] = (counts[(p.dark, p.size)] ?? 0) + 1;
    }
    int area(String size) =>
        size.split('x').map(int.parse).reduce((a, b) => a * b);
    final keys = counts.keys.toList()
      ..sort(
        (a, b) => a.$1 != b.$1
            ? (a.$1 ? -1 : 1)
            : area(b.$2).compareTo(area(a.$2)) != 0
            ? area(b.$2).compareTo(area(a.$2))
            : b.$2.compareTo(a.$2),
      );
    return [for (final k in keys) (dark: k.$1, size: k.$2, count: counts[k]!)];
  }
}
