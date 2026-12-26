import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/payments/swiss_address.dart';
import 'package:quail/src/payments/swiss_checks.dart';
import 'package:quail/src/payments/swiss_qr_bill.dart';

bool _referenceOk(String type, String ref) => switch (type) {
  'QRR' => qrrValid(ref),
  'SCOR' => scorValid(ref),
  'NON' => ref.isEmpty,
  _ => false,
};

/// Reads Swiss QR-bills (`SPC`, version 2, ADR 0049), checking the IBAN,
/// the currency and the reference.
final class SwissQrBillParser implements ContentParser {
  /// Creates the parser.
  const factory() = SwissQrBillParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final l = text.replaceAll('\r', '').split('\n');
    if (l.first != 'SPC') {
      return null;
    }
    MalformedContent bad() =>
        MalformedContent('swiss', MalformedReason.invalidField, text);
    if (l.length < 31 || !l[1].startsWith('02') || l[30] != 'EPD') {
      return bad();
    }
    final creditor = SwissAddress.fromLines(l.sublist(4, 11));
    if (creditor == null ||
        !ibanValid(l[3]) ||
        !const {'CH', 'LI'}.contains(l[3].substring(0, 2).toUpperCase()) ||
        !const {'CHF', 'EUR'}.contains(l[19]) ||
        !_referenceOk(l[27], l[28])) {
      return bad();
    }
    return SwissQrBill(
      iban: l[3],
      creditor: creditor,
      currency: l[19],
      amount: l[18].isEmpty ? null : l[18],
      debtor: SwissAddress.fromLines(l.sublist(20, 27)),
      referenceType: l[27],
      reference: l[28].isEmpty ? null : l[28],
      message: l[29].isEmpty ? null : l[29],
      billing: l.length > 31 && l[31].isNotEmpty ? l[31] : null,
    );
  }
}
