import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart'
    show CameraPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_camera/quail_camera.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'fake_camera_platform.dart';

const _cams = [
  CameraDescription(
    name: 'back',
    lensDirection: CameraLensDirection.back,
    sensorOrientation: 90,
  ),
  CameraDescription(
    name: 'front',
    lensDirection: CameraLensDirection.front,
    sensorOrientation: 270,
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeCameraPlatform platform;
  setUp(() => CameraPlatform.instance = platform = FakeCameraPlatform());

  testWidgets('shows the camera preview once open', (t) async {
    final s = CameraFrameSource(cameras: () async => _cams);
    Widget preview() => Directionality(
      textDirection: TextDirection.ltr,
      child: Builder(builder: s.buildPreview),
    );
    await t.pumpWidget(preview());
    expect(find.byKey(const Key('texture')), findsNothing);
    await t.runAsync(s.start);
    await t.pumpWidget(preview());
    expect(find.byKey(const Key('texture')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(s.dispose);
  });

  test('streams Y planes with geometry and controls', () async {
    final s = CameraFrameSource(cameras: () async => _cams);
    await s.start();
    await s.start();
    expect(platform.calls, contains('initialize yuv420'));
    final next = s.frames.first;
    platform.push(Uint8List(64 * 48), 60, 48, 64);
    final frame = await next;
    expect((frame.width, frame.rowStride), (60, 64));
    expect(s.geometry.value?.rotation, 90);
    await s.setTorch(on: true);
    expect(s.torchOn, isTrue);
    await s.setZoom(20);
    expect(s.zoom, 8);
    await s.focusAt(0.5, 0.5);
    await s.freeze();
    await s.unfreeze();
    expect(s.lenses.map((l) => l.id), ['back', 'front']);
    await s.selectLens(s.lenses.last);
    expect(s.lens.id, 'front');
    expect(s.geometry.value, isNull);
    await s.stop();
    await s.selectLens(s.lenses.first);
    expect(s.camera, isNull);
    await s.setTorch(on: true);
    expect(s.torchOn, isFalse);
    await s.dispose();
    expect(
      platform.calls,
      containsAll(['flash torch', 'zoom 8.0', 'pause', 'resume', 'dispose']),
    );
  });

  test('access errors and missing cameras become failures', () async {
    platform
      ..failCode = 'CameraAccessDeniedWithoutPrompt'
      ..failures = 1;
    final denied = CameraFrameSource(cameras: () async => _cams);
    await expectLater(denied.start(), throwsA(isA<CameraPermissionDenied>()));
    platform
      ..failCode = 'Other'
      ..failures = 1;
    await expectLater(denied.start(), throwsA(isA<SourceFailed>()));
    platform
      ..failCode = 'CameraPermissionsRequestOngoing'
      ..failures = 1;
    await denied.start();
    expect(denied.camera, isNotNull);
    await denied.dispose();
    final none = CameraFrameSource(cameras: () async => const []);
    await expectLater(none.start(), throwsA(isA<CameraMissing>()));
  });
}
