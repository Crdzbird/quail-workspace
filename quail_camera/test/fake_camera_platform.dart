import 'dart:async';
import 'dart:math';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// A camera platform that streams pushed images and records calls.
final class FakeCameraPlatform extends CameraPlatform
    with MockPlatformInterfaceMixin {
  /// The error code `initializeCamera` throws, if any.
  String? failCode;

  /// How many times `initializeCamera` may fail before it works.
  int failures = 0;

  /// Calls made, by name.
  final List<String> calls = [];

  final StreamController<CameraImageData> _images =
      StreamController.broadcast();
  final StreamController<CameraErrorEvent> _errors =
      StreamController.broadcast();

  /// Streams a Y plane of [width] by [height] with [stride] bytes per row.
  void push(Uint8List y, int width, int height, int stride) => _images.add(
    CameraImageData(
      format: const CameraImageFormat(ImageFormatGroup.yuv420, raw: 35),
      planes: [CameraImagePlane(bytes: y, bytesPerRow: stride)],
      height: height,
      width: width,
    ),
  );

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      const Stream.empty();

  @override
  Future<int> createCameraWithSettings(
    CameraDescription d,
    MediaSettings? s,
  ) async => 1;

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int id) => Stream.value(
    CameraInitializedEvent(
      id,
      1280,
      720,
      ExposureMode.auto,
      true,
      FocusMode.auto,
      true,
    ),
  );

  @override
  Stream<CameraErrorEvent> onCameraError(int id) => _errors.stream;

  @override
  Future<void> initializeCamera(
    int id, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {
    calls.add('initialize ${imageFormatGroup.name()}');
    final code = failCode;
    if (code != null && failures-- > 0) {
      throw PlatformException(code: code);
    }
  }

  @override
  bool supportsImageStreaming() => true;

  @override
  Stream<CameraImageData> onStreamedFrameAvailable(
    int id, {
    CameraImageStreamOptions? options,
  }) => _images.stream;

  @override
  Future<double> getMinZoomLevel(int id) async => 1;

  @override
  Future<double> getMaxZoomLevel(int id) async => 8;

  @override
  Future<void> setZoomLevel(int id, double zoom) async =>
      calls.add('zoom $zoom');

  @override
  Future<void> setFlashMode(int id, FlashMode mode) async =>
      calls.add('flash ${mode.name}');

  @override
  Future<void> setFocusPoint(int id, Point<double>? point) async =>
      throw CameraException('setFocusPointFailed', 'not supported');

  @override
  Future<void> pausePreview(int id) async => calls.add('pause');

  @override
  Future<void> resumePreview(int id) async => calls.add('resume');

  @override
  Future<void> dispose(int id) async => calls.add('dispose');

  @override
  Widget buildPreview(int id) => const SizedBox(key: Key('texture'));
}
