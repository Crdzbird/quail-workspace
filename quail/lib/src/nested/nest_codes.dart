import 'package:quail/src/api/logo_solver.dart';
import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/nested/qr_nested_code.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_options.dart';

/// A code of [inner] inside a code of [outer] (ADR 0071). The outer code is
/// encoded at level H and its centre cleared through the logo solver
/// (`solveLogo`, a square of padding 0 that ends on module edges, within
/// half of each block's correction); the inner code, at [innerEcc] with a
/// quiet zone of [innerQuietZone] modules, fills the square.
///
/// The outer version is [outerVersion] when given; otherwise it is the
/// smallest from the payload's own whose square takes at least [minShare]
/// of the outer symbol's width. Versions with an alignment pattern at the
/// centre (7 to 13, 21 to 27, 35, 37, 38 and 40) cannot be cleared there.
/// Throws an [ArgumentError] when no version up to 40 qualifies.
QrNestedCode nestCodes(
  String outer,
  String inner, {
  int? outerVersion,
  double minShare = 0.2,
  EccLevel innerEcc = EccLevel.medium,
  int innerQuietZone = 2,
}) {
  final small = QrEncoder(options: EncodeOptions(ecc: innerEcc)).encode(inner);
  for (var v = outerVersion ?? 1; v <= (outerVersion ?? 40); v++) {
    final big = QrEncoder(
      options: EncodeOptions(ecc: EccLevel.high, minVersion: v),
    ).encode(outer);
    final width = (solveLogo(big, _square(1)).maxWidth + 1e-6).floor();
    final box = width.isOdd ? width : width - 1;
    final fit = box < 1 ? null : solveLogo(big, _square(box));
    if (big.version != v ||
        fit == null ||
        !fit.fits ||
        (outerVersion == null && box < minShare * big.size)) {
      continue;
    }
    return QrNestedCode(
      outer: big,
      inner: small,
      hidden: fit.hidden,
      box: box,
      innerQuietZone: innerQuietZone,
    );
  }
  throw ArgumentError.value(outer, 'outer', 'leaves no room for a code');
}

QrLogo _square(int side) => QrLogo(
  width: side.toDouble(),
  height: side.toDouble(),
  padding: 0,
  keepAlignment: false,
);
