import 'dart:convert';

import 'package:quail/src/analyzer/bytes_equal.dart';
import 'package:quail/src/analyzer/padded_frame.dart';
import 'package:quail/src/analyzer/qr_verification.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:quail/src/core/run_off.dart';
import 'package:quail/src/native/abi.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/qr_read_options.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_read_result.dart';

/// The round-trip verifier (R6, ADR 0022): renders geometry with the core
/// rasterizer, decodes it with the quail reader and compares the payload.
/// It never logs the payload.
final class QrVerifier {
  /// Creates a verifier rendering at [pixelsPerModule] (1 to 64) on a light
  /// page [margin] modules wide. With [secondChance] the reader may use its
  /// styled-code fallback (ADR 0018); other scanners have no such pass, so
  /// it is off by default.
  const factory({int pixelsPerModule, int margin, bool secondChance}) =
      QrVerifier._;

  const new _({
    this.pixelsPerModule = 4,
    this.margin = 2,
    this.secondChance = false,
  });

  /// Pixels per module of the render.
  final int pixelsPerModule;

  /// Light page around the drawn canvas, in modules.
  final int margin;

  /// Whether the reader's second chance may run.
  final bool secondChance;

  /// Verifies that [geometry] reads back as [expected] bytes.
  QrVerification verify(QrGeometry geometry, List<int> expected) {
    final watch = Stopwatch()..start();
    if (!quailHasReader()) {
      return QrVerification(
        matches: false,
        elapsed: watch.elapsed,
        supported: false,
      );
    }
    final frame = paddedFrame(
      geometry.rasterize(pixelsPerModule),
      margin * pixelsPerModule,
    );
    final scan = decodeFrame(
      frame,
      pipeline: QrReadPipeline([QrReadOptions(secondChance: secondChance)]),
    );
    QrReadResult? hit;
    for (final r in scan.results) {
      if (r.isValid && hit == null) {
        hit = r;
      }
    }
    return QrVerification(
      matches: hit != null && bytesEqual(hit.rawBytes, expected),
      elapsed: watch.elapsed,
      result: hit,
    );
  }

  /// Verifies that [geometry] reads back as [text] in UTF-8.
  QrVerification verifyText(QrGeometry geometry, String text) =>
      verify(geometry, utf8.encode(text));

  /// Runs [verify] on a short-lived isolate.
  Future<QrVerification> verifyInBackground(
    QrGeometry geometry,
    List<int> expected,
  ) => runOff(() => verify(geometry, expected));
}
