import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/matter/base38.dart';
import 'package:quail/src/matter/bit_fields.dart';
import 'package:quail/src/matter/matter_setup_content.dart';

/// Reads Matter pairing codes, `MT:` (ADR 0049). Only the first of several
/// device payloads is read, and optional TLV data is skipped.
final class MatterParser implements ContentParser {
  /// Creates the parser.
  const factory() = MatterParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    if (!text.startsWith('MT:')) {
      return null;
    }
    final bytes = base38Decode(text.substring(3).split('*').first);
    if (bytes == null || bytes.length < 11) {
      return MalformedContent('matter', MalformedReason.badEncoding, text);
    }
    final [version, vid, pid, flow, discovery, disc, pass, _] = unpackMatter(
      bytes,
    );
    if (version != 0 || flow == 3) {
      return MalformedContent('matter', MalformedReason.invalidField, text);
    }
    return MatterSetupContent(
      vendorId: vid,
      productId: pid,
      discriminator: disc,
      passcode: pass,
      discovery: discovery,
      flow: flow,
    );
  }
}
