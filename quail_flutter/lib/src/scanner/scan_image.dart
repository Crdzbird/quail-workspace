import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/flutter_image_decoder.dart';

/// Reads the codes in an encoded image (ADR 0045): PNG, JPEG, WebP, GIF or
/// anything else the engine decodes, from a file, a drop, the clipboard or
/// the share sheet. Uses the still image pipeline unless told otherwise.
Future<QrScanFrame> scanImage(
  Uint8List encoded, {
  QrReadPipeline pipeline = QrReadPipeline.stillImage,
}) async => decodeFrame(await decodeImageBytes(encoded), pipeline: pipeline);
