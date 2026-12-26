import 'dart:async';

import 'package:quail/quail.dart';

/// Acts on scan hints for a [source] when the hint policy asks for it
/// (ADR 0038): zooms toward the suggested factor at most once per
/// [settle], and turns the torch on when more light is needed.
final class ScanAssist {
  /// Creates the assist for [source].
  factory(FrameSource source, {Duration settle}) = ScanAssist._;

  new _(this.source, {this.settle = const Duration(milliseconds: 800)});

  /// The camera acted on.
  final FrameSource source;

  /// Least time between two zoom changes.
  final Duration settle;

  final Stopwatch _since = Stopwatch()..start();
  bool _settling = false;

  /// Applies [advisor]'s latest zoom and [hints] under its policy.
  void apply(ScanHintAdvisor advisor, Set<ScanHint> hints) {
    final policy = advisor.policy;
    final suggested = advisor.zoom;
    if (policy.autoZoom && suggested != null && source is ZoomControl) {
      _zoom(source as ZoomControl, suggested);
    }
    if (policy.autoTorch && hints.contains(ScanHint.moreLight)) {
      final light = source is TorchControl ? source as TorchControl : null;
      if (light != null && !light.torchOn) {
        unawaited(light.setTorch(on: true));
      }
    }
  }

  void _zoom(ZoomControl zoom, double factor) {
    if (_settling && _since.elapsed < settle) {
      return;
    }
    final target = (zoom.zoom * factor).clamp(zoom.minZoom, zoom.maxZoom);
    if (target - zoom.zoom < 0.1) {
      return;
    }
    _settling = true;
    _since.reset();
    unawaited(zoom.setZoom(target));
  }
}
