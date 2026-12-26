import 'package:quail/src/analyzer/qr_scan_verdict.dart';
import 'package:quail/src/random/qr_random_look.dart';
import 'package:quail/src/random/qr_random_options.dart';
import 'package:quail/src/random/qr_random_safety.dart';
import 'package:quail/src/random/roll_look.dart';

/// Makes random looks for codes, limited by [options] (ADR 0027).
final class QrRandomizer {
  /// Creates a randomizer.
  const factory({QrRandomOptions options}) = QrRandomizer._;

  const new _({this.options = const QrRandomOptions()});

  /// What the looks may pick.
  final QrRandomOptions options;

  /// Most seeds the scannable mode tries before it gives up.
  static const int tries = 16;

  /// The seed of try [attempt] (0 to [tries] - 1) for [seed]: [seed]
  /// itself, then steps of the golden ratio of 2^32, so a re-rolled look
  /// never lands on the look of a neighbouring seed (ADR 0028).
  static int retrySeed(int seed, int attempt) =>
      attempt == 0 ? seed : ((seed & _mask) + attempt * _golden) & _mask;

  static const int _mask = 0xFFFFFFFF;

  static const int _golden = 0x9E3779B1;

  /// A look for [data] from [seed], with a logo spec when [logo]. The same
  /// data, seed and options give the same look on every platform. In the
  /// scannable mode the seeds of [retrySeed] are tried until a look is
  /// inside the safe envelope with an ok verdict; after [tries] the last
  /// one is returned, so check `inside` and `report`. The look's `seed`
  /// gives the same look again.
  QrRandomLook look(String data, {int seed = 0, bool logo = false}) {
    final count = options.safety == QrRandomSafety.scannable ? tries : 1;
    var current = rollLook(data, seed, options, logo: logo);
    for (var i = 1; i < count && !_good(current); i++) {
      current = rollLook(data, retrySeed(seed, i), options, logo: logo);
    }
    return current;
  }

  static bool _good(QrRandomLook look) =>
      look.inside && look.report.verdict == QrScanVerdict.ok;
}
