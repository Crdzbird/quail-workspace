import 'dart:async';

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';

/// Feeds frames to [decode] one at a time; while a frame is decoding only
/// the newest arrival waits, and the rest are dropped and counted (ADR
/// 0008). Dropped frames were never copied, so nothing leaks.
final class LatestWins {
  /// Creates a scheduler over [decode].
  factory(Future<QrScanFrame> Function(FrameView frame) decode) = LatestWins._;

  new _(this.decode);

  /// Decodes one frame.
  final Future<QrScanFrame> Function(FrameView frame) decode;

  final StreamController<QrScanFrame> _out = StreamController();
  StreamSubscription<FrameView>? _input;
  FrameView? _waiting;
  bool _inputDone = false;
  int _dropped = 0;

  /// The decode in progress, if any.
  Future<void>? running;

  /// Results for [frames]; cancelling stops reading [frames].
  Stream<QrScanFrame> bind(Stream<FrameView> frames) {
    _out
      ..onListen = () {
        _input = frames.listen(_onFrame, onError: _out.addError, onDone: _done);
      }
      ..onCancel = () async {
        _waiting = null;
        await _input?.cancel();
      };
    return _out.stream;
  }

  void _onFrame(FrameView frame) {
    if (running == null) {
      running = _run(frame);
      return;
    }
    if (_waiting != null) {
      _dropped++;
    }
    _waiting = frame;
  }

  Future<void> _done() async {
    _inputDone = true;
    if (running == null) {
      await _out.close();
    }
  }

  Future<void> _run(FrameView frame) async {
    try {
      final result = await decode(frame);
      _out.add(result.withDropped(_dropped));
      _dropped = 0;
    } on Object catch (error, stack) {
      _out.addError(error, stack);
    }
    final next = _waiting;
    _waiting = null;
    running = next == null ? null : _run(next);
    if (next == null && _inputDone) {
      await _out.close();
    }
  }
}
