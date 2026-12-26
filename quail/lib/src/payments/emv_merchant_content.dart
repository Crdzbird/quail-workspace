import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/payments/crc16.dart';
import 'package:quail/src/payments/emv_tlv.dart';

/// Brazil's Pix in an EMV merchant code.
const String pixGui = 'br.gov.bcb.pix';

/// Thailand's PromptPay in an EMV merchant code.
const String promptPayAid = 'A000000677010111';

/// An EMVCo merchant presented QR code (ADR 0049), as used by Pix,
/// PromptPay, and many national schemes: fields 00 to 99 except the
/// checksum, which [toPayload] adds.
final class EmvMerchantContent extends QrContent {
  /// Creates a code from its [fields], in order.
  const factory(List<EmvField> fields) = EmvMerchantContent._;

  const new _(this.fields);

  /// The fields, without the checksum (63).
  final List<EmvField> fields;

  /// The value of field [id], or null.
  String? field(int id) => fieldOf(fields, id);

  /// The subfields of template [id] (such as a merchant account, 26 to 51,
  /// or additional data, 62), or null.
  List<EmvField>? template(int id) => switch (field(id)) {
    final v? => readTlv(v),
    null => null,
  };

  /// Merchant name (59).
  String? get merchantName => field(59);

  /// Merchant city (60).
  String? get merchantCity => field(60);

  /// Transaction amount (54), as written.
  String? get amount => field(54);

  /// ISO 4217 numeric currency (53), such as `986` for the real.
  String? get currency => field(53);

  /// ISO 3166 country (58).
  String? get country => field(58);

  /// The merchant account template whose first subfield is [gui].
  List<EmvField>? accountOf(String gui) {
    for (var id = 2; id <= 51; id++) {
      final t = template(id);
      if (t != null && fieldOf(t, 0)?.toLowerCase() == gui.toLowerCase()) {
        return t;
      }
    }
    return null;
  }

  /// The Pix key, when this is a Pix code.
  String? get pixKey => switch (accountOf(pixGui)) {
    final t? => fieldOf(t, 1),
    null => null,
  };

  /// The PromptPay phone (01), tax id (02) or e-wallet (03), as written.
  String? get promptPayTarget => switch (accountOf(promptPayAid)) {
    final t? => fieldOf(t, 1) ?? fieldOf(t, 2) ?? fieldOf(t, 3),
    null => null,
  };

  @override
  String toPayload() {
    final body = '${writeTlv(fields)}6304';
    return '$body${emvCrc(body)}';
  }
}
