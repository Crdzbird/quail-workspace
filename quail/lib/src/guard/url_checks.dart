import 'dart:convert';

import 'package:quail/src/guard/guard_code.dart';
import 'package:quail/src/guard/guard_finding.dart';

/// Schemes that can run code or reach local data when opened.
const Set<String> dangerousSchemes = {
  'javascript',
  'data',
  'file',
  'intent',
  'content',
  'blob',
  'vbscript',
};

/// A built-in, offline list of URL shorteners (ADR 0012).
const Set<String> urlShorteners = {
  'bit.ly',
  'bit.do',
  'buff.ly',
  'cutt.ly',
  'goo.gl',
  'is.gd',
  'lnkd.in',
  'ow.ly',
  'qrco.de',
  'rb.gy',
  'rebrand.ly',
  's.id',
  'shorturl.at',
  't.co',
  't.ly',
  'tiny.cc',
  'tinyurl.com',
  'v.gd',
};

final RegExp _ipv4 = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');
final RegExp _latin = RegExp('[a-zA-ZÀ-ɏ]');
final RegExp _cyrillicGreek = RegExp('[Ͱ-ϿЀ-ӿ]');

final RegExp _hexPair = RegExp(r'^[0-9A-Fa-f]{2}$');

String _percentDecoded(String text) {
  final bytes = <int>[];
  for (var i = 0; i < text.length; i++) {
    final pair = i + 3 <= text.length ? text.substring(i + 1, i + 3) : '';
    if (text[i] == '%' && _hexPair.hasMatch(pair)) {
      bytes.add(int.parse(pair, radix: 16));
      i += 2;
      continue;
    }
    bytes.addAll(utf8.encode(text[i]));
  }
  return utf8.decode(bytes, allowMalformed: true);
}

/// The authority (`user@host:port`) as written in [raw].
String rawAuthority(String raw) {
  final start = raw.indexOf('://');
  final rest = start < 0 ? raw : raw.substring(start + 3);
  final end = rest.indexOf(RegExp('[/?#]'));
  return end < 0 ? rest : rest.substring(0, end);
}

/// The host as written in [raw], percent-escapes decoded, lower-case.
String rawHost(String raw) {
  final authority = rawAuthority(raw);
  final host = authority.substring(authority.lastIndexOf('@') + 1);
  final port = host.startsWith('[') ? -1 : host.lastIndexOf(':');
  final bare = port < 0 ? host : host.substring(0, port);
  return _percentDecoded(bare).toLowerCase();
}

/// Findings for a link [uri] scanned as [raw], with [allowed] schemes.
List<GuardFinding> checkUrl(Uri uri, String raw, Set<String> allowed) {
  final scheme = uri.scheme.toLowerCase();
  final host = rawHost(raw);
  final labels = host.split('.');
  return [
    if (dangerousSchemes.contains(scheme))
      GuardFinding(GuardCode.dangerousScheme, scheme),
    if (scheme == 'http') const GuardFinding(GuardCode.insecureScheme, 'http'),
    if (!allowed.contains(scheme) && scheme != 'http')
      GuardFinding(GuardCode.schemeNotAllowed, scheme),
    if (uri.userInfo.isNotEmpty || rawAuthority(raw).contains('@'))
      GuardFinding(GuardCode.userInfoInUrl, host),
    if (_ipv4.hasMatch(host) || host.startsWith('['))
      GuardFinding(GuardCode.ipAddressHost, host),
    if (labels.any((l) => l.startsWith('xn--')))
      GuardFinding(GuardCode.punycodeHost, host),
    if (host.codeUnits.any((c) => c > 127))
      GuardFinding(GuardCode.nonAsciiHost, host),
    if (_latin.hasMatch(host) && _cyrillicGreek.hasMatch(host))
      GuardFinding(GuardCode.mixedScriptHost, host),
    if (urlShorteners.any((s) => host == s || host.endsWith('.$s')))
      GuardFinding(GuardCode.urlShortener, host),
  ];
}
