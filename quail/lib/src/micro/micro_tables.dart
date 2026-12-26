import 'package:quail/src/reference/ecc_level.dart';

/// One Micro QR symbol choice (ISO/IEC 18004:2015 Table 9, as in
/// zxing-cpp's decoder): version, level, its symbol number in the format
/// information, data codewords (the last is 4 bits in M1 and M3) and error
/// correction codewords.
typedef MicroSpec = ({
  int version,
  EccLevel ecc,
  int number,
  int data,
  int correction,
});

/// Every Micro QR version and level, smallest first.
const List<MicroSpec> microSpecs = [
  (version: 1, ecc: EccLevel.low, number: 0, data: 3, correction: 2),
  (version: 2, ecc: EccLevel.low, number: 1, data: 5, correction: 5),
  (version: 2, ecc: EccLevel.medium, number: 2, data: 4, correction: 6),
  (version: 3, ecc: EccLevel.low, number: 3, data: 11, correction: 6),
  (version: 3, ecc: EccLevel.medium, number: 4, data: 9, correction: 8),
  (version: 4, ecc: EccLevel.low, number: 5, data: 16, correction: 8),
  (version: 4, ecc: EccLevel.medium, number: 6, data: 14, correction: 10),
  (version: 4, ecc: EccLevel.quartile, number: 7, data: 10, correction: 14),
];

/// Micro QR data modes: indicator value and character count bits for
/// versions M1 to M4 (0 where the mode is not allowed).
enum MicroMode {
  /// Digits.
  numeric(0, [3, 4, 5, 6]),

  /// The 45 character alphanumeric set.
  alphanumeric(1, [0, 3, 4, 5]),

  /// Bytes (ISO/IEC 8859-1; Micro QR has no ECI).
  byte(2, [0, 0, 4, 5]);

  new(this.indicator, this.countBits);

  /// Mode indicator value, written in version - 1 bits.
  final int indicator;

  /// Character count bits per version.
  final List<int> countBits;
}
