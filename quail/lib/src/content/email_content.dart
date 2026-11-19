part of 'qr_content.dart';

/// An email draft (`mailto:`, RFC 6068).
final class EmailContent extends QrContent {
  /// Creates a draft.
  const factory(
    List<String> to, {
    List<String> cc,
    String? subject,
    String? body,
  }) = EmailContent._;

  const new _(this.to, {this.cc = const [], this.subject, this.body});

  /// Recipients.
  final List<String> to;

  /// Copy recipients.
  final List<String> cc;

  /// Subject, if any.
  final String? subject;

  /// Body, if any.
  final String? body;

  @override
  String toPayload() {
    final address = to.map(Uri.encodeComponent).join(',');
    final params = {
      'cc': cc.isEmpty ? null : cc.join(','),
      'subject': subject,
      'body': body,
    };
    return 'mailto:$address${_query(params)}';
  }
}
