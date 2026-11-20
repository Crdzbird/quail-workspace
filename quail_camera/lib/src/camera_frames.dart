import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Plane 0 of a camera image as a frame (ADR 0019): the Y plane as gray8
/// for YUV formats, BGRA as is; null for formats the reader cannot use.
FrameView? frameOf({
  required Uint8List bytes,
  required int width,
  required int height,
  required int bytesPerRow,
  required ImageFormatGroup group,
  int frameId = 0,
  Duration? timestamp,
}) {
  final format = switch (group) {
    ImageFormatGroup.yuv420 || ImageFormatGroup.nv21 => QrPixelFormat.gray8,
    ImageFormatGroup.bgra8888 => QrPixelFormat.bgra8888,
    ImageFormatGroup.jpeg || ImageFormatGroup.unknown => null,
  };
  if (format == null || bytes.length < bytesPerRow * (height - 1) + width) {
    return null;
  }
  return FrameView(
    pixels: bytes,
    width: width,
    height: height,
    rowStride: bytesPerRow,
    format: format,
    frameId: frameId,
    timestamp: timestamp,
  );
}

/// How far the device is turned clockwise from portrait, in degrees.
int deviceDegrees(DeviceOrientation orientation) => switch (orientation) {
  DeviceOrientation.portraitUp => 0,
  DeviceOrientation.landscapeLeft => 90,
  DeviceOrientation.portraitDown => 180,
  DeviceOrientation.landscapeRight => 270,
};

/// The clockwise rotation that makes [camera]'s frames upright while the
/// device is held at [orientation].
int frameRotation(CameraDescription camera, DeviceOrientation orientation) {
  final device = deviceDegrees(orientation);
  return camera.lensDirection == CameraLensDirection.front
      ? (camera.sensorOrientation + device) % 360
      : (camera.sensorOrientation - device + 360) % 360;
}
