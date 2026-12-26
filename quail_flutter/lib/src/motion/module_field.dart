import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:quail/internal.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';

const int _animated = 255;
const int _pinned = 128;

bool _asData(ModuleRole role, QrStyle s) => switch (role) {
  ModuleRole.data ||
  ModuleRole.format ||
  ModuleRole.version ||
  ModuleRole.darkModule => true,
  ModuleRole.timing => s.timingAsData,
  ModuleRole.finderFrame => s.finderFrame.shape == EyeShape.asData,
  ModuleRole.finderBall => s.finderBall.shape == EyeShape.asData,
  ModuleRole.alignmentFrame => s.alignmentFrame.shape == EyeShape.asData,
  ModuleRole.alignmentBall => s.alignmentBall.shape == EyeShape.asData,
  ModuleRole.separator => false,
};

/// One byte per module of [scene]: 1 where its data layer draws a module.
/// Mirrors the core's geometry builder.
Uint8List drawnModules(QuailScene scene) {
  final code = scene.code;
  final roles = moduleRoles(code.version);
  final hidden = scene.hidden;
  final out = Uint8List(code.size * code.size);
  for (var y = 0; y < code.size; y++) {
    for (var x = 0; x < code.size; x++) {
      final i = y * code.size + x;
      final role = roles.roleAt(x, y);
      final excavated =
          hidden != null && hidden[i] != 0 && role == ModuleRole.data;
      if (_asData(role, scene.style) && code.modules[i] != 0 && !excavated) {
        out[i] = 1;
      }
    }
  }
  return out;
}

/// Field states of a transition from [from] (null to reveal) to [to], one
/// byte per module: 0 absent, 128 pinned, 255 animated. With [share],
/// modules drawn in both are pinned in `to` and absent in `from`, so they
/// stay still (stable module identity).
({Uint8List? from, Uint8List to}) fieldStates(
  Uint8List? from,
  Uint8List to, {
  required bool share,
}) {
  final shared = share && from != null && from.length == to.length;
  Uint8List levels(Uint8List drawn, int Function(int i) level) {
    final out = Uint8List(drawn.length);
    for (var i = 0; i < drawn.length; i++) {
      if (drawn[i] != 0) {
        out[i] = level(i);
      }
    }
    return out;
  }

  return (
    from: from == null
        ? null
        : levels(from, (i) => shared && to[i] != 0 ? 0 : _animated),
    to: levels(to, (i) => shared && from[i] != 0 ? _pinned : _animated),
  );
}

/// An image with one pixel per module of [states] (red = state), drawn
/// and rasterised synchronously, which every backend supports.
ui.Image fieldImage(Uint8List states, int size) {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  for (final level in const [_pinned, _animated]) {
    final points = <double>[];
    for (var i = 0; i < states.length; i++) {
      if (states[i] == level) {
        points
          ..add(i % size + 0.5)
          ..add(i ~/ size + 0.5);
      }
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.fromList(points),
      ui.Paint()
        ..color = ui.Color.fromARGB(255, level, 0, 0)
        ..strokeWidth = 1
        ..strokeCap = ui.StrokeCap.square
        ..isAntiAlias = false,
    );
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(size, size);
  picture.dispose();
  return image;
}
