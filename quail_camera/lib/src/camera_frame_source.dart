import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:quail_camera/src/camera_controls.dart';
import 'package:quail_camera/src/camera_lenses.dart';
import 'package:quail_camera/src/camera_link.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Frames and preview from the `camera` plugin on Android and iOS (R14,
/// ADR 0019): the Y plane as gray8, no per-pixel Dart code, all controls.
final class CameraFrameSource
    with CameraControls
    implements PreviewSource, LensControl {
  /// Creates a source; [cameras] lists the cameras (the plugin's
  /// `availableCameras` by default).
  factory({
    ResolutionPreset resolution,
    int? fps,
    QrLensFacing facing,
    Future<List<CameraDescription>> Function() cameras,
  }) = CameraFrameSource._;

  new _({
    this.resolution = ResolutionPreset.high,
    this.fps,
    this.facing = QrLensFacing.back,
    this.cameras = availableCameras,
  });

  /// Capture size; about 720p by default.
  final ResolutionPreset resolution;

  /// Frames per second to ask for, or the platform's default.
  final int? fps;

  /// Which way the first lens faces.
  final QrLensFacing facing;

  /// Lists the cameras.
  final Future<List<CameraDescription>> Function() cameras;

  final CameraLink _link = CameraLink(
    StreamController.broadcast(),
    ValueNotifier(null),
  );
  List<CameraDescription> _all = const [];
  CameraDescription? _current;

  @override
  CameraController? get camera => _link.camera;

  @override
  Stream<FrameView> get frames => _link.frames.stream;

  @override
  ValueListenable<PreviewGeometry?> get geometry => _link.geometry;

  @override
  List<QrLens> get lenses => [for (final c in _all) lensOf(c)];

  @override
  QrLens get lens => lensOf(_current ?? _all.first);

  @override
  Widget buildPreview(BuildContext context) => switch (camera) {
    final CameraController c => CameraPreview(c),
    null => const SizedBox.expand(),
  };

  @override
  Future<void> start() async {
    if (_link.camera != null) return;
    _all = await cameras();
    if (_all.isEmpty) {
      throw const CameraMissing();
    }
    final chosen = _current ??= preferredCamera(_all, facing);
    await _link.open(chosen, resolution, fps: fps);
    await resetControls();
  }

  @override
  Future<void> stop() => _link.close();

  @override
  Future<void> dispose() => _link.close().then((_) => _link.frames.close());

  @override
  Future<void> selectLens(QrLens lens) async {
    _current = _all.firstWhere((c) => c.name == lens.id);
    if (_link.camera != null) {
      await _link.close();
      await start();
    }
  }
}
