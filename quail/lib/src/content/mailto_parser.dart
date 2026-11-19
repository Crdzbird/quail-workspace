import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/field_codec.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';

final RegExp _address = RegExp(r'^[^@\s<>,;:]{1,64}@[^@\s<>,;:]{1,255}$');

/// Reads `mailto:` (RFC 6068) and `MATMSG:TO:..;SUB:..;BODY:..;;`.
final class MailtoParser implements ContentParser {
  /// Creates the parser.
  const factory() = MailtoParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final trimmed = text.trim();
    final mailto = afterPrefix(trimmed, 'mailto:');
    final matmsg = afterPrefix(trimmed, 'MATMSG:');
    if (mailto == null && matmsg == null) {
      return null;
    }
    final email = mailto != null ? _mailto(mailto) : _matmsg(matmsg!);
    final ok =
        email != null &&
        [...email.to, ...email.cc].every(_address.hasMatch) &&
        email.to.isNotEmpty;
    return ok
        ? email
        : MalformedContent('mailto', MalformedReason.invalidField, text);
  }

  EmailContent? _mailto(String rest) {
    final query = rest.indexOf('?');
    final to = (query < 0 ? rest : rest.substring(0, query))
        .split(',')
        .where((a) => a.isNotEmpty)
        .map(Uri.decodeComponent)
        .toList();
    final params = query < 0
        ? const <String, String>{}
        : Uri.splitQueryString(rest.substring(query + 1));
    final cc = params['cc']?.split(',') ?? const <String>[];
    return EmailContent(
      to,
      cc: cc,
      subject: params['subject'],
      body: params['body'],
    );
  }

  EmailContent? _matmsg(String rest) {
    final fields = splitFields(rest);
    if (fields == null) {
      return null;
    }
    return EmailContent(
      fields['TO'] ?? const [],
      subject: fields['SUB']?.first,
      body: fields['BODY']?.first,
    );
  }
}
