import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:quail_camera/src/camera_frames.dart';
import 'package:quail_camera/src/camera_lenses.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// One open camera streaming frames into [frames] and its geometry into
/// [geometry].
final class CameraLink {
  /// Creates a link that is not open yet.
  factory(
    StreamController<FrameView> frames,
    ValueNotifier<PreviewGeometry?> geometry,
  ) = CameraLink._;

  new _(this.frames, this.geometry);

  /// Where frames go.
  final StreamController<FrameView> frames;

  /// Where the geometry goes.
  final ValueNotifier<PreviewGeometry?> geometry;

  /// The open camera, if any.
  CameraController? camera;

  final Stopwatch _clock = Stopwatch();
  int _id = 0;

  /// Opens [description] and starts streaming; retries once while
  /// Android is still asking for permission.
  Future<void> open(
    CameraDescription description,
    ResolutionPreset resolution, {
    int? fps,
    bool retry = true,
  }) async {
    final c = CameraController(
      description,
      resolution,
      fps: fps,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    try {
      await c.initialize();
    } on CameraException catch (e) {
      await c.dispose();
      if (retry && e.code == 'CameraPermissionsRequestOngoing') {
        await open(description, resolution, fps: fps, retry: false);
        return;
      }
      throw failureOf(e) ?? SourceFailed(e);
    }
    camera = c;
    _clock.start();
    await c.startImageStream((image) => _add(c, image));
  }

  void _add(CameraController c, CameraImage image) {
    final plane = image.planes.first;
    final frame = frameOf(
      bytes: plane.bytes,
      width: image.width,
      height: image.height,
      bytesPerRow: plane.bytesPerRow,
      group: image.format.group,
      frameId: _id++,
      timestamp: _clock.elapsed,
    );
    if (frame == null || frames.isClosed) {
      return;
    }
    geometry.value = PreviewGeometry(
      imageWidth: image.width,
      imageHeight: image.height,
      rotation: frameRotation(c.description, c.value.deviceOrientation),
      mirrored: c.description.lensDirection == CameraLensDirection.front,
    );
    frames.add(frame);
  }

  /// Stops streaming and releases the camera.
  Future<void> close() async {
    final c = camera;
    camera = null;
    geometry.value = null;
    if (c == null) {
      return;
    }
    await (c.value.isStreamingImages ? c.stopImageStream() : null);
    await c.dispose();
  }
}
