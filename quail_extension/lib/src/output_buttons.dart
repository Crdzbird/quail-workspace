import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_extension/src/downloads.dart';
import 'package:quail_extension/src/svg_of.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// PNG bytes of the boundary under [key], at four times its size.
Future<Uint8List> capturePng(GlobalKey key) async {
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await box.toImage(pixelRatio: 4);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// SVG and PNG downloads and a PNG copy of [url] drawn with [look]; the
/// PNG comes from the boundary under [key]. [onStatus] says what happened.
Widget outputButtons({
  required String url,
  required QrRandomLook look,
  required GlobalKey key,
  required ValueChanged<String> onStatus,
}) => Wrap(
  spacing: 8,
  children: [
    OutlinedButton(
      onPressed: () => download(
        'quail-qr.svg',
        'image/svg+xml',
        utf8.encode(svgOf(url, look)),
      ),
      child: const Text('SVG'),
    ),
    OutlinedButton(
      onPressed: () async =>
          download('quail-qr.png', 'image/png', await capturePng(key)),
      child: const Text('PNG'),
    ),
    OutlinedButton(
      onPressed: () async {
        await copyPng(await capturePng(key));
        onStatus('Copied as PNG');
      },
      child: const Text('Copy'),
    ),
  ],
);
