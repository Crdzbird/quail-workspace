import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/gray_painter.dart';
import 'package:quail_gallery/src/features/sticker_photos.dart';

Widget _card(String name, FrameView photo) {
  final check = QrStickerCheck.of(photo);
  return SizedBox(
    width: 200,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomPaint(
          size: const Size.square(180),
          painter: GrayPainter(photo, step: 2),
        ),
        const SizedBox(height: 4),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(check.text ?? 'no code read'),
        Text(
          '${check.warn ? 'Warning' : 'No warning'}: risk '
          '${check.risk.toStringAsFixed(2)}',
        ),
        Text(check.reasons.map((r) => r.name).join(', ')),
      ],
    ),
  );
}

/// The sticker-swap check on a poster as printed and with a sticker of
/// another code over its code: the code read, the risk and its reasons.
Widget stickerDemo() => Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    for (final MapEntry(:key, :value) in stickerPhotos().entries)
      _card(key, value),
  ],
);
