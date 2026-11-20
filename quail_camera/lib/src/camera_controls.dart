import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Torch, zoom, focus and freeze on the open [camera] (ADR 0019); each
/// does nothing while no camera is open.
mixin CameraControls
    implements TorchControl, ZoomControl, FocusControl, FreezeControl {
  /// The open camera, if any.
  CameraController? get camera;

  @override
  bool torchOn = false;

  @override
  double minZoom = 1;

  @override
  double maxZoom = 1;

  @override
  double zoom = 1;

  /// Reads the zoom range of a newly opened camera and resets the torch.
  Future<void> resetControls() async {
    final c = camera;
    minZoom = await c?.getMinZoomLevel() ?? 1;
    maxZoom = await c?.getMaxZoomLevel() ?? 1;
    zoom = minZoom;
    torchOn = false;
  }

  @override
  Future<void> setTorch({required bool on}) async {
    await camera?.setFlashMode(on ? FlashMode.torch : FlashMode.off);
    torchOn = on && camera != null;
  }

  @override
  Future<void> setZoom(double factor) async {
    zoom = factor.clamp(minZoom, maxZoom);
    await camera?.setZoomLevel(zoom);
  }

  /// Focus is best effort: a camera that cannot focus on a point keeps
  /// its own focus.
  @override
  Future<void> focusAt(double x, double y) async {
    try {
      await camera?.setFocusPoint(Offset(x, y));
    } on CameraException {
      return;
    }
  }

  @override
  Future<void> freeze() async {
    await camera?.pausePreview();
  }

  @override
  Future<void> unfreeze() async {
    await camera?.resumePreview();
  }
}
