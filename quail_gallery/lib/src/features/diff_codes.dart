import 'dart:typed_data';

import 'package:quail_flutter/quail_flutter.dart';

/// The menu code at [text], version 4 with mask 2, so two printings
/// differ only where their data does.
QrCode menuCode(String text) => const QrEncoder(
  options: EncodeOptions(minVersion: 4, maxVersion: 4, mask: 2),
).encode(text);

/// A photo of a proof of [code] whose printer dropped or added ink at
/// four modules, 6 pixels a module, softened as a camera would.
FrameView misprintPhoto(QrCode code) {
  final modules = Uint8List.fromList(code.modules);
  for (final (x, y) in [(12, 14), (20, 11), (15, 22), (25, 18)]) {
    modules[y * code.size + x] ^= 1;
  }
  final misprint = QrCode(
    version: code.version,
    ecc: code.ecc,
    mask: code.mask,
    modules: modules,
  );
  final r = const QrRenderer().geometry(misprint).rasterize(6);
  final soft = Uint8List(r.gray.length);
  for (var i = 0; i < soft.length; i++) {
    final down = i + r.width < soft.length ? r.gray[i + r.width] : r.gray[i];
    soft[i] = (r.gray[i] * 3 + down) ~/ 4;
  }
  return FrameView(pixels: soft, width: r.width, height: r.height);
}
