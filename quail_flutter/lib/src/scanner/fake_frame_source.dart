import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/fake_controls.dart';
import 'package:quail_flutter/src/scanner/preview_geometry.dart';
import 'package:quail_flutter/src/scanner/preview_source.dart';

/// A source for tests and demos (ADR 0020): frames come from [push], the
/// preview is [preview], and every control is recorded instead of acting
/// on hardware. With [failure] set, [start] throws it.
final class FakeFrameSource
    with FakeControls
    implements PreviewSource, FreezeControl {
  /// Creates a source whose frames have [frame] geometry.
  factory(PreviewGeometry frame, {Widget preview, Exception? failure}) =
      FakeFrameSource._;

  new _(this._frame, {this.preview = const SizedBox.expand(), this.failure});

  final PreviewGeometry _frame;
  final StreamController<FrameView> _frames = StreamController.broadcast();
  final ValueNotifier<PreviewGeometry?> _geometry = ValueNotifier(null);

  /// What [buildPreview] shows.
  final Widget preview;

  /// What [start] throws, if anything.
  Exception? failure;

  /// Whether the source is running.
  bool running = false;

  /// Whether [dispose] was called.
  bool disposed = false;

  /// Whether the preview is frozen.
  bool frozen = false;

  @override
  Stream<FrameView> get frames => _frames.stream;

  @override
  ValueListenable<PreviewGeometry?> get geometry => _geometry;

  @override
  Widget buildPreview(BuildContext context) => preview;

  @override
  Future<void> start() async {
    final error = failure;
    if (error != null) {
      throw error;
    }
    running = true;
    _geometry.value = _frame;
  }

  @override
  Future<void> stop() async => running = false;

  @override
  Future<void> dispose() async {
    disposed = true;
    await _frames.close();
  }

  /// Delivers [frame] if the source is running.
  void push(FrameView frame) => running ? _frames.add(frame) : null;

  @override
  Future<void> freeze() async => frozen = true;

  @override
  Future<void> unfreeze() async => frozen = false;
}
