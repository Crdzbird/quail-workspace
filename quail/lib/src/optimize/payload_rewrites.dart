import 'package:quail/src/content/contact_format.dart';
import 'package:quail/src/content/content_registry.dart';
import 'package:quail/src/content/qr_content.dart';

/// A rewrite of a payload with the same meaning, and what it did.
typedef PayloadRewrite = ({String text, String change});

final RegExp _url = RegExp(
  r'^(https?)://([A-Za-z0-9.-]+)(:\d+)?(.*)$',
  caseSensitive: false,
);

/// [text] as a URL with its scheme and host in capitals (both are case
/// insensitive, and capitals fit QR's alphanumeric mode), without a default
/// port and without a lone root slash; all in capitals when [anyCase] says
/// the path ignores case too (ADR 0039).
PayloadRewrite? rewriteUrl(String text, {required bool anyCase}) {
  final m = _url.firstMatch(text);
  if (m == null) {
    return null;
  }
  final scheme = m[1]!.toUpperCase();
  final port = m[3];
  final keepPort = port != null && port != (scheme == 'HTTPS' ? ':443' : ':80');
  final rest = m[4]! == '/' ? '' : m[4]!;
  final out =
      '$scheme://${m[2]!.toUpperCase()}${keepPort ? port : ''}'
      '${anyCase ? rest.toUpperCase() : rest}';
  return out == text
      ? null
      : (text: out, change: 'URL in capitals where case does not matter');
}

/// [text] as a `tel:` link with only the digits and a leading plus.
PayloadRewrite? rewritePhone(String text) {
  if (!text.toLowerCase().startsWith('tel:')) {
    return null;
  }
  final number = text.substring(4).replaceAll(RegExp('[^0-9+]'), '');
  final out = 'TEL:$number';
  return out == text ? null : (text: out, change: 'phone number digits only');
}

bool _same(ContactContent a, ContactContent b) =>
    a.name == b.name &&
    a.phones.join('\n') == b.phones.join('\n') &&
    a.emails.join('\n') == b.emails.join('\n') &&
    a.organization == b.organization &&
    a.url == b.url &&
    a.address == b.address &&
    a.note == b.note;

/// [text] as a MeCard when it is a vCard whose every field survives.
PayloadRewrite? rewriteContact(String text) {
  final registry = ContentRegistry.standard();
  final parsed = registry.parse(text);
  if (parsed is! ContactContent || parsed.format != ContactFormat.vcard) {
    return null;
  }
  final out = ContactContent(
    parsed.name,
    phones: parsed.phones,
    emails: parsed.emails,
    organization: parsed.organization,
    url: parsed.url,
    address: parsed.address,
    note: parsed.note,
    format: ContactFormat.mecard,
  ).toPayload();
  final back = registry.parse(out);
  return back is ContactContent && _same(parsed, back)
      ? (text: out, change: 'vCard written as a shorter MeCard')
      : null;
}
