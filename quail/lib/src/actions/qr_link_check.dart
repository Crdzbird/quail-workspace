import 'package:meta/meta.dart';
import 'package:quail/src/actions/qr_link_risk.dart';

const Set<String> _script = {'javascript', 'data', 'file', 'vbscript', 'blob'};
final RegExp _ipv4 = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');

Set<QrLinkRisk> _risks(Uri uri) {
  final host = uri.host;
  return {
    if (_script.contains(uri.scheme)) QrLinkRisk.scriptScheme,
    if (uri.scheme == 'http') QrLinkRisk.notHttps,
    if (uri.userInfo.isNotEmpty) QrLinkRisk.userInfo,
    if (_ipv4.hasMatch(host) || host.contains(':')) QrLinkRisk.ipAddress,
    if (host.split('.').any((l) => l.startsWith('xn--')) ||
        host.contains('%') ||
        host.codeUnits.any((c) => c > 127))
      QrLinkRisk.lookAlikeHost,
    if (uri.hasPort && uri.port != 80 && uri.port != 443)
      QrLinkRisk.unusualPort,
  };
}

/// A safety preview of a scanned link (ADR 0046): the host to show the user
/// before opening, and the risks found. A link with no risks is not proven
/// safe; it only avoids these common tricks.
@immutable
final class QrLinkCheck {
  /// Checks [uri].
  factory of(Uri uri) => QrLinkCheck._(uri, _risks(uri));

  const new _(this.uri, this.risks);

  /// The link.
  final Uri uri;

  /// The risks found, empty when none.
  final Set<QrLinkRisk> risks;

  /// The host to show in large type, so the user sees where the link goes.
  String get host => uri.host;

  /// Whether no risk was found.
  bool get clean => risks.isEmpty;
}
