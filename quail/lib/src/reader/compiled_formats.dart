import 'dart:typed_data';

import 'package:quail/src/api/quail_exception.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_format.dart';
import 'package:quail/src/reader/qr_read_options.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';

const int _notCompiled = 10;

const Set<QrFormat> _later = {QrFormat.microQrCode, QrFormat.rmqrCode};

Set<QrFormat>? _cache;

bool _reads(QrFormat format) {
  final frame = FrameView(pixels: Uint8List(64), width: 8, height: 8);
  try {
    decodeFrame(
      frame,
      pipeline: QrReadPipeline([
        QrReadOptions(formats: {format}),
      ]),
    );
    return true;
  } on QuailException catch (e) {
    if (e.status == _notCompiled) {
      return false;
    }
    rethrow;
  }
}

/// The formats this build of quail reads (ADR 0043). QR is always there;
/// Data Matrix, Aztec, PDF417, MaxiCode and linear barcodes are added with
/// the `formats` build define. Needs the core loaded on the web.
Set<QrFormat> compiledFormats() => _cache ??= {
  for (final f in QrFormat.values)
    if (!_later.contains(f) && _reads(f)) f,
};
