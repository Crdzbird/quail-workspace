import 'dart:convert';

import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/qr_content.dart';

final RegExp _amount = RegExp(r'^EUR(\d{1,9})(?:\.(\d{1,2}))?$');

/// Reads an EPC QR code (EPC069-12, versions 001 and 002): service tag
/// `BCD`, version, character set, `SCT`, BIC, name, IBAN, amount,
/// purpose, structured reference, text, one field per line, at most 331
/// bytes. IBAN and BIC checksums are left to `ContentGuard`.
final class EpcParser implements ContentParser {
  /// Creates the parser.
  const factory() = EpcParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final lines = text.split(RegExp(r'\r?\n'));
    if (lines.first.trim() != 'BCD') {
      return null;
    }
    MalformedContent bad(MalformedReason r) => MalformedContent('epc', r, text);
    if (utf8.encode(text).length > 331 || lines.length > 12) {
      return bad(MalformedReason.tooLarge);
    }
    String at(int i) => i < lines.length ? lines[i].trim() : '';
    final version = at(1);
    final name = at(5);
    final iban = at(6).replaceAll(' ', '').toUpperCase();
    final bic = at(4);
    final money = _amount.firstMatch(at(7));
    final structured = at(9);
    final remittance = at(10);
    final valid =
        (version == '001' || version == '002') &&
        RegExp(r'^[1-8]$').hasMatch(at(2)) &&
        at(3) == 'SCT' &&
        (version == '002' || bic.isNotEmpty) &&
        name.isNotEmpty &&
        name.length <= 70 &&
        RegExp(r'^[A-Z]{2}\d{2}[A-Z0-9]{1,30}$').hasMatch(iban) &&
        (at(7).isEmpty || money != null) &&
        at(8).length <= 4 &&
        structured.length <= 35 &&
        remittance.length <= 140 &&
        (structured.isEmpty || remittance.isEmpty);
    if (!valid) {
      return bad(MalformedReason.invalidField);
    }
    final cents = money == null
        ? null
        : int.parse(money[1]!) * 100 +
              int.parse((money[2] ?? '0').padRight(2, '0'));
    if (cents == 0) {
      return bad(MalformedReason.invalidField);
    }
    return EpcPaymentContent(
      name: name,
      iban: iban,
      bic: bic.isEmpty ? null : bic,
      amountCents: cents,
      purpose: at(8).isEmpty ? null : at(8),
      reference: structured.isEmpty ? null : structured,
      text: remittance.isEmpty ? null : remittance,
    );
  }
}
