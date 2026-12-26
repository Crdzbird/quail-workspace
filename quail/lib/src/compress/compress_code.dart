import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/compress/base41.dart';
import 'package:quail/src/compress/compressed_payload.dart';
import 'package:quail/src/compress/qr_compression.dart';
import 'package:quail/src/reference/encode_options.dart';

/// Compresses [text] behind [link] like `compressPayload`, and encodes
/// both forms with [options] so the app can keep the smaller code
/// (ADR 0068).
QrCompression compressCode(
  String text, {
  required String link,
  EncodeOptions options = const EncodeOptions(),
}) {
  final (dictionary, bytes) = packText(text);
  final payload = '$link$compressedTag${base41Encode(bytes)}';
  final encoder = QrEncoder(options: options);
  return QrCompression(
    original: text,
    payload: payload,
    dictionary: dictionary,
    before: encoder.encode(text),
    after: encoder.encode(payload),
  );
}
