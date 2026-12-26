import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_camera/src/camera_frames.dart';
import 'package:quail_camera/src/camera_lenses.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _back = CameraDescription(
  name: 'b',
  lensDirection: CameraLensDirection.back,
  sensorOrientation: 90,
);
const _front = CameraDescription(
  name: 'f',
  lensDirection: CameraLensDirection.front,
  sensorOrientation: 270,
);

void main() {
  test('plane 0 becomes a frame for usable formats', () {
    final bytes = Uint8List(64 * 10);
    for (final (group, format) in [
      (ImageFormatGroup.yuv420, QrPixelFormat.gray8),
      (ImageFormatGroup.nv21, QrPixelFormat.gray8),
      (ImageFormatGroup.bgra8888, QrPixelFormat.bgra8888),
    ]) {
      final f = frameOf(
        bytes: bytes,
        width: 60,
        height: 10,
        bytesPerRow: 64,
        group: group,
        frameId: 3,
      )!;
      expect(f.format, format);
      expect(f.rowStride, 64);
      expect(f.frameId, 3);
    }
    for (final group in [ImageFormatGroup.jpeg, ImageFormatGroup.unknown]) {
      expect(
        frameOf(
          bytes: bytes,
          width: 60,
          height: 10,
          bytesPerRow: 64,
          group: group,
        ),
        isNull,
      );
    }
    expect(
      frameOf(
        bytes: Uint8List(10),
        width: 60,
        height: 10,
        bytesPerRow: 64,
        group: ImageFormatGroup.yuv420,
      ),
      isNull,
    );
  });

  test('rotation follows the sensor and the device', () {
    expect(frameRotation(_back, DeviceOrientation.portraitUp), 90);
    expect(frameRotation(_back, DeviceOrientation.landscapeLeft), 0);
    expect(frameRotation(_back, DeviceOrientation.landscapeRight), 180);
    expect(frameRotation(_back, DeviceOrientation.portraitDown), 270);
    expect(frameRotation(_front, DeviceOrientation.portraitUp), 270);
    expect(frameRotation(_front, DeviceOrientation.landscapeLeft), 0);
  });

  test('lenses, the preferred camera and access failures', () {
    const wide = CameraDescription(
      name: 'w',
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 90,
      lensType: CameraLensType.wide,
    );
    const ext = CameraDescription(
      name: 'e',
      lensDirection: CameraLensDirection.external,
      sensorOrientation: 0,
      lensType: CameraLensType.ultraWide,
    );
    expect(preferredCamera([_front, _back, wide], QrLensFacing.back), wide);
    expect(preferredCamera([_front, _back], QrLensFacing.back), _back);
    expect(preferredCamera([_front], QrLensFacing.back), _front);
    expect(lensOf(ext).facing, QrLensFacing.external);
    expect(lensOf(ext).type, QrLensType.ultraWide);
    expect(lensOf(_front).facing, QrLensFacing.front);
    expect(
      lensOf(
        const CameraDescription(
          name: 't',
          lensDirection: CameraLensDirection.back,
          sensorOrientation: 90,
          lensType: CameraLensType.telephoto,
        ),
      ).type,
      QrLensType.telephoto,
    );
    expect(
      failureOf(CameraException('CameraAccessDenied', null)),
      isA<CameraPermissionDenied>(),
    );
    expect(
      (failureOf(CameraException('CameraAccessDeniedWithoutPrompt', null))!
              as CameraPermissionDenied)
          .canAsk,
      isFalse,
    );
    expect(
      failureOf(CameraException('CameraAccessRestricted', null)),
      isA<CameraRestricted>(),
    );
    expect(failureOf(CameraException('other', null)), isNull);
  });
}
