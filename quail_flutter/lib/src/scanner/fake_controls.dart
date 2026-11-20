import 'package:quail/quail.dart';

/// Recorded torch, zoom, focus and lens controls for `FakeFrameSource`.
mixin FakeControls
    implements TorchControl, ZoomControl, FocusControl, LensControl {
  /// The points passed to [focusAt].
  final List<(double, double)> focused = [];

  @override
  bool torchOn = false;

  @override
  Future<void> setTorch({required bool on}) async => torchOn = on;

  @override
  double get minZoom => 1;

  @override
  double get maxZoom => 4;

  @override
  double zoom = 1;

  @override
  Future<void> setZoom(double factor) async =>
      zoom = factor.clamp(minZoom, maxZoom);

  @override
  Future<void> focusAt(double x, double y) async => focused.add((x, y));

  @override
  final List<QrLens> lenses = const [
    QrLens('back', facing: QrLensFacing.back, type: QrLensType.wide),
    QrLens('front', facing: QrLensFacing.front),
  ];

  @override
  QrLens lens = const QrLens(
    'back',
    facing: QrLensFacing.back,
    type: QrLensType.wide,
  );

  @override
  Future<void> selectLens(QrLens lens) async => this.lens = lens;
}
