import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';

/// The colour of [part] in the X-ray view; codewords use [codewordColor].
Color xrayColor(QrXrayPart part) => switch (part) {
  QrXrayPart.finder => const Color(0xFFD32F2F),
  QrXrayPart.separator => const Color(0xFFFFCDD2),
  QrXrayPart.timing => const Color(0xFFF57C00),
  QrXrayPart.alignment => const Color(0xFF7B1FA2),
  QrXrayPart.format => const Color(0xFF1976D2),
  QrXrayPart.version => const Color(0xFF00838F),
  QrXrayPart.darkModule => const Color(0xFF212121),
  QrXrayPart.data => const Color(0xFF388E3C),
  QrXrayPart.errorCorrection => const Color(0xFFA5D6A7),
  QrXrayPart.remainder => const Color(0xFF9E9E9E),
};

/// The colour of a codeword of [block] out of [blocks]: a hue per block,
/// strong for data and pale for error correction ([ecc]).
Color codewordColor(int block, int blocks, {required bool ecc}) =>
    HSLColor.fromAHSL(
      1,
      (90 + 360 * block / blocks) % 360,
      0.55,
      ecc ? 0.78 : 0.45,
    ).toColor();

/// [base] darkened for a dark module or lightened for a light one, so
/// the code shows through its colours.
Color xrayShade(Color base, {required bool dark}) => dark
    ? Color.lerp(base, const Color(0xFF000000), 0.55)!
    : Color.lerp(base, const Color(0xFFFFFFFF), 0.55)!;
