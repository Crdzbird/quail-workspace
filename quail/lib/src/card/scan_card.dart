import 'dart:math';

import 'package:quail/src/card/card_code.dart';
import 'package:quail/src/card/cell_print.dart';
import 'package:quail/src/card/qr_card_phone.dart';
import 'package:quail/src/card/qr_test_card.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/light.dart';
import 'package:quail/src/simulate/resample.dart';

const double _print = 20;

/// Points [phone] at every code of [card] in turn, as printed at 20
/// pixels per millimetre on white paper, and returns the payloads it read
/// (ADR 0083). Deterministic for a [seed].
Set<String> scanTestCard(QrTestCard card, QrCardPhone phone, {int seed = 1}) {
  final random = Random(seed);
  final read = <String>{};
  for (final cell in card.cells) {
    final paper = padded(printCell(cell), (2 * _print).round());
    final seen = shrink(paper, phone.pixelsPerMm / _print);
    final soft = blur(seen, boxRadius(phone.focusMm * phone.pixelsPerMm));
    final photo = dim(soft, 1, random, noise: phone.noise);
    final text = decodeFrame(
      FrameView(pixels: photo.px, width: photo.w, height: photo.h),
    ).results.firstOrNull?.text;
    if (text != null) {
      read.add(text);
    }
  }
  return read;
}
