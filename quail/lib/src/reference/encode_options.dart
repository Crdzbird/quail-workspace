import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/eci_policy.dart';

/// Options for the reference encoder; the same fields as the C++ core.
final class EncodeOptions with KeyedValue {
  /// Creates options; defaults match the C++ `EncodeOptions`.
  const factory({
    EccLevel ecc,
    int minVersion,
    int maxVersion,
    int mask,
    bool boostEcc,
    EciPolicy eci,
  }) = EncodeOptions._;

  const new _({
    this.ecc = EccLevel.medium,
    this.minVersion = 1,
    this.maxVersion = 40,
    this.mask = -1,
    this.boostEcc = true,
    this.eci = EciPolicy.auto,
  });

  /// Requested error correction level.
  final EccLevel ecc;

  /// Smallest version to consider (1 to 40).
  final int minVersion;

  /// Largest version to consider (1 to 40).
  final int maxVersion;

  /// Forced mask 0 to 7, or -1 to choose by penalty.
  final int mask;

  /// Whether to raise the level while the chosen version still fits.
  final bool boostEcc;

  /// When to add an ECI 26 (UTF-8) header to text.
  final EciPolicy eci;

  /// Whether every field is in range.
  bool get isValid =>
      minVersion >= 1 &&
      maxVersion <= 40 &&
      minVersion <= maxVersion &&
      mask >= -1 &&
      mask <= 7;

  @override
  Object get valueKey => (ecc, minVersion, maxVersion, mask, boostEcc, eci);
}
