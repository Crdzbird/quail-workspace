import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/matter/base38.dart';
import 'package:quail/src/matter/bit_fields.dart';
import 'package:quail/src/matter/verhoeff.dart';

const Set<int> _banned = {
  0,
  11111111,
  22222222,
  33333333,
  44444444,
  55555555,
  66666666,
  77777777,
  88888888,
  99999999,
  12345678,
  87654321,
};

/// A Matter smart home pairing code, `MT:` and base 38 (ADR 0049).
final class MatterSetupContent extends QrContent {
  /// Creates the code of a device; [discovery] is a bit mask (1 Soft AP,
  /// 2 BLE, 4 on network) and [flow] 0 standard, 1 user intent, 2 custom.
  const factory({
    required int vendorId,
    required int productId,
    required int discriminator,
    required int passcode,
    int discovery,
    int flow,
  }) = MatterSetupContent._;

  const new _({
    required this.vendorId,
    required this.productId,
    required this.discriminator,
    required this.passcode,
    this.discovery = 2,
    this.flow = 0,
  });

  /// Vendor id, 16 bits.
  final int vendorId;

  /// Product id, 16 bits.
  final int productId;

  /// Discriminator, 12 bits.
  final int discriminator;

  /// Setup passcode, 1 to 99999998.
  final int passcode;

  /// Discovery capabilities bit mask.
  final int discovery;

  /// Commissioning flow.
  final int flow;

  /// Whether the passcode is one Matter allows (not trivial or banned).
  bool get passcodeAllowed =>
      passcode >= 1 && passcode <= 99999998 && !_banned.contains(passcode);

  /// The manual pairing code: 11 digits, or 21 with vendor and product for
  /// a non-standard flow, ending in a Verhoeff check digit.
  String get manualCode {
    final long = flow != 0;
    final first = (long ? 4 : 0) | (discriminator >> 10);
    final second = ((discriminator >> 8) & 3) << 14 | (passcode & 0x3FFF);
    final digits = StringBuffer()
      ..write(first)
      ..write(second.toString().padLeft(5, '0'))
      ..write((passcode >> 14).toString().padLeft(4, '0'));
    if (long) {
      digits
        ..write(vendorId.toString().padLeft(5, '0'))
        ..write(productId.toString().padLeft(5, '0'));
    }
    final s = digits.toString();
    return '$s${verhoeffDigit(s)}';
  }

  @override
  String toPayload() {
    final bytes = packMatter([
      0,
      vendorId,
      productId,
      flow,
      discovery,
      discriminator,
      passcode,
      0,
    ]);
    return 'MT:${base38Encode(bytes)}';
  }
}
