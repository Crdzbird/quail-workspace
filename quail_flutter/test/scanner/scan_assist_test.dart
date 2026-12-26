import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/scanner/scan_assist.dart';

import 'scanner_support.dart';

final class _Camera implements FrameSource, ZoomControl, TorchControl {
  final List<double> zooms = [];
  bool light = false;

  @override
  double zoom = 1;

  @override
  double get minZoom => 1;

  @override
  double get maxZoom => 4;

  @override
  Future<void> setZoom(double factor) async {
    zooms.add(factor);
    zoom = factor;
  }

  @override
  bool get torchOn => light;

  @override
  Future<void> setTorch({required bool on}) async => light = on;

  @override
  Stream<FrameView> get frames => const Stream.empty();

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  test('a small code zooms in once per settle, dim frames turn on light', () {
    final camera = _Camera();
    final advisor = ScanHintAdvisor(
      policy: const QrHintPolicy(autoZoom: true, autoTorch: true),
    )..add(decodeFrame(codeFrame('https://example.com/zoom')));
    expect(advisor.zoom, closeTo(1.5, 0.01));
    final assist = ScanAssist(camera)..apply(advisor, const {});
    expect(camera.zooms, [closeTo(1.5, 0.01)]);
    assist.apply(advisor, const {});
    expect(camera.zooms, hasLength(1));
    assist.apply(advisor, const {ScanHint.moreLight});
    expect(camera.light, isTrue);
  });

  test('nothing happens unless the policy asks for it', () {
    final camera = _Camera();
    final advisor = ScanHintAdvisor()
      ..add(decodeFrame(codeFrame('https://example.com/zoom')));
    ScanAssist(camera).apply(advisor, const {ScanHint.moreLight});
    expect(camera.zooms, isEmpty);
    expect(camera.light, isFalse);
  });
}
