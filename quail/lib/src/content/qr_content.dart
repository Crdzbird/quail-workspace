import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/content/contact_format.dart';
import 'package:quail/src/content/field_codec.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/otp_type.dart';
import 'package:quail/src/content/wifi_security.dart';

part 'calendar_content.dart';
part 'contact_content.dart';
part 'crypto_payment_content.dart';
part 'deep_link_content.dart';
part 'email_content.dart';
part 'epc_payment_content.dart';
part 'geo_content.dart';
part 'malformed_content.dart';
part 'otp_auth_content.dart';
part 'phone_content.dart';
part 'sms_content.dart';
part 'text_content.dart';
part 'url_content.dart';
part 'wifi_content.dart';

/// Typed content of a QR payload (R20, ADR 0012). Each value builds its
/// payload with [toPayload], and the matching parser reads it back.
///
/// Apps may add their own kinds by extending this class and registering a
/// `ContentParser` for them. New built-in kinds may come in minor versions,
/// so a `switch` over contents needs a default case (ADR 0032).
abstract base class QrContent with KeyedValue {
  /// Lets subclasses be constant.
  const new();

  /// The payload text, escaped for the format.
  String toPayload();

  /// Two contents of the same type are equal when their payloads are.
  @override
  Object get valueKey => toPayload();
}

String _query(Map<String, String?> params) {
  final parts = [
    for (final MapEntry(:key, :value) in params.entries)
      if (value != null) '$key=${Uri.encodeComponent(value)}',
  ];
  return parts.isEmpty ? '' : '?${parts.join('&')}';
}
