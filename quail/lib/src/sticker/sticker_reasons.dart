import 'dart:math';

import 'package:quail/src/doctor/photo_gray.dart';
import 'package:quail/src/doctor/symbol_signal.dart';
import 'package:quail/src/geometry/qr_homography.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/select_results.dart';
import 'package:quail/src/sticker/qr_sticker_reason.dart';
import 'package:quail/src/sticker/quiet_profile.dart';
import 'package:quail/src/sticker/sticker_geometry.dart';
import 'package:quail/src/sticker/stray_finders.dart';

final QrReadPipeline _all = QrReadPipeline([
  for (final p in QrReadPipeline.stillImage.passes) p.withErrors(),
], budget: QrReadPipeline.stillImage.budget);

List<Spot> _box(QrReadResult r, double margin) {
  final n = (r.info.version ?? 1) * 4 + 17;
  return grownQuad(QrHomography.fromCorners(r.corners), n, margin);
}

bool _overlaps(QrReadResult r, List<Spot> zone) {
  final c = resultCenter(r);
  return r.corners.any((p) => insideQuad(zone, p.x * 1.0, p.y * 1.0)) ||
      insideQuad(zone, c.x, c.y);
}

/// The payload of the largest code in [photo] and the evidence that it
/// was stuck over another code (ADR 0074): side changes count above a
/// quarter of the symbol's contrast, dips above 0.15 of it. No evidence
/// when no code decodes.
({String? text, Set<QrStickerReason> reasons}) stickerReasons(FrameView photo) {
  final all = decodeFrame(photo, pipeline: _all).results;
  final valid = all.where((r) => r.isValid);
  final main = valid.isEmpty
      ? null
      : valid.reduce((a, b) => resultArea(a) >= resultArea(b) ? a : b);
  final version = main?.info.version;
  if (main == null || version == null) {
    return (text: null, reasons: const {});
  }
  final n = version * 4 + 17;
  final gray = photoGray(photo);
  final s = symbolSignal(gray, main.corners, n);
  final module = sqrt(resultArea(main)) / n;
  final others = [
    for (final r in all)
      if (r != main) r,
  ];
  final owned = [for (final r in all) _box(r, 1)];
  final near = _box(main, n + 4);
  final stray = [
    for (final f in findFinders(
      gray,
      ((s.light - s.contrast / 2) * 255).round(),
      (s.contrast * 255 / 5).round(),
    ))
      if (owned.every((q) => !insideQuad(q, f.x, f.y)) &&
          insideQuad(near, f.x, f.y) &&
          f.module > module * 0.4 &&
          f.module < module * 2.5)
        f,
  ];
  final sides = quietProfiles(
    gray,
    QrHomography.fromCorners(main.corners),
    n,
    s.contrast,
  );
  final shadows = sides.where((p) => p.shadow > 0.15).length;
  return (
    text: main.text,
    reasons: {
      if (others.any((r) => _overlaps(r, _box(main, 3))))
        QrStickerReason.secondCode,
      if (stray.isNotEmpty) QrStickerReason.partialCode,
      if (shadows > 0) QrStickerReason.shadow,
      if (sides.where((p) => p.edge > 0.25).length >= 2)
        QrStickerReason.stickerEdge,
      if (sides.where((p) => p.outside > 0.25).length >= 3)
        QrStickerReason.surroundingsBreak,
    },
  );
}
