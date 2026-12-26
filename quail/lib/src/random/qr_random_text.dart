import 'package:quail/src/random/qr_random_look.dart';
import 'package:quail/src/random/qr_random_options.dart';
import 'package:quail/src/random/qr_randomizer.dart';

/// Random looks straight from a payload (ADR 0027).
extension QrRandomText on String {
  /// A random look for this text; see `QrRandomizer.look`.
  QrRandomLook randomLook({
    int seed = 0,
    QrRandomOptions options = const QrRandomOptions(),
    bool logo = false,
  }) => QrRandomizer(options: options).look(this, seed: seed, logo: logo);
}
