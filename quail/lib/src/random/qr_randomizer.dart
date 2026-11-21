import 'package:quail/src/analyzer/qr_scan_verdict.dart';
import 'package:quail/src/random/qr_random_look.dart';
import 'package:quail/src/random/qr_random_options.dart';
import 'package:quail/src/random/qr_random_safety.dart';
import 'package:quail/src/random/roll_look.dart';

/// Makes random looks for codes, limited by [options] (ADR 0027).
final class QrRandomizer {
  /// Creates a randomizer.
  const factory([QrRandomOptions options]) = QrRandomizer._;

  const new _([this.options = const QrRandomOptions()]);

  /// What the looks may pick.
  final QrRandomOptions options;

  /// Most seeds the scannable mode tries before it gives up.
  static const int tries = 16;

  /// A look for [data] from [seed], with a logo spec when [logo]. The same
  /// data, seed and options give the same look on every platform. In the
  /// scannable mode seeds [seed], [seed] + 1 and so on are tried until a
  /// look is inside the safe envelope with an ok verdict; after [tries]
  /// the last one is returned, so check `inside` and `report`.
  QrRandomLook look(String data, {int seed = 0, bool logo = false}) {
    final count = options.safety == QrRandomSafety.scannable ? tries : 1;
    var current = rollLook(data, seed, options, logo: logo);
    for (var i = 1; i < count && !_good(current); i++) {
      current = rollLook(data, seed + i, options, logo: logo);
    }
    return current;
  }

  static bool _good(QrRandomLook look) =>
      look.inside && look.report.verdict == QrScanVerdict.ok;
}
