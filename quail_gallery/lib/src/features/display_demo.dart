import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/png_button.dart';

const _wifi = QuailCode(
  data: 'WIFI:T:WPA;S:quail-guest;P:hello-quail;;',
  style: QrStyle(data: ModuleStyle(shape: ModuleShape.rounded, scale: 0.9)),
);

/// A Wi-Fi code in a display, and the PNG a share sheet would get.
Widget displayDemo() => Wrap(
  spacing: 24,
  runSpacing: 16,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    SizedBox(
      width: 300,
      height: 400,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: Colors.black26)),
        child: const QuailDisplay(
          code: _wifi,
          title: 'quail-guest',
          caption: 'Scan to join the Wi-Fi',
        ),
      ),
    ),
    const PngButton(code: _wifi),
  ],
);
