import 'package:meta/meta.dart';
import 'package:quail/src/actions/qr_action_kind.dart';
import 'package:quail/src/actions/qr_link_check.dart';

/// One thing to offer for a scanned code (ADR 0046). quail does not launch
/// anything: the app opens [uri], saves [fileText] as a file named
/// [fileName], or copies [text], with the plugins it already uses.
@immutable
final class QrAction {
  /// Creates an action.
  const factory(
    QrActionKind kind, {
    Uri? uri,
    QrLinkCheck? link,
    String? text,
    String? fileName,
    String? fileText,
    String? mimeType,
  }) = QrAction._;

  const new _(
    this.kind, {
    this.uri,
    this.link,
    this.text,
    this.fileName,
    this.fileText,
    this.mimeType,
  });

  /// What it does.
  final QrActionKind kind;

  /// The URI to open, such as `tel:`, `mailto:` or `geo:`.
  final Uri? uri;

  /// The safety preview, for links.
  final QrLinkCheck? link;

  /// Text to copy, such as a Wi-Fi password.
  final String? text;

  /// File name for a contact card or event, such as `contact.vcf`.
  final String? fileName;

  /// File contents for a contact card or event.
  final String? fileText;

  /// MIME type of the file, such as `text/vcard`.
  final String? mimeType;
}
