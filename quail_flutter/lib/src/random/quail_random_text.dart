import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/random/random_look_paint.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// A random styled code straight from a payload (ADR 0027).
extension QuailRandomText on String {
  /// A `QuailCode` with a random look from [seed] and [options]; with a
  /// [logo] the look also places it. The same arguments give the same
  /// code on every platform.
  QuailCode toRandomQuailCode({
    int seed = 0,
    QrRandomOptions options = const QrRandomOptions(),
    ImageProvider? logo,
  }) => randomLook(
    seed: seed,
    options: options,
    logo: logo != null,
  ).toQuailCode(this, logo: logo);
}
