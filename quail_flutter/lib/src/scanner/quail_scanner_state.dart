import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/found_feedback.dart';
import 'package:quail_flutter/src/scanner/hint_voice.dart';
import 'package:quail_flutter/src/scanner/quail_scanner.dart';
import 'package:quail_flutter/src/scanner/scanner_layers.dart';
import 'package:quail_flutter/src/scanner/scanner_message.dart';
import 'package:quail_flutter/src/scanner/scanner_state.dart';
import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';

const Duration _loop = Duration(seconds: 2);
const Duration _flash = Duration(milliseconds: 350);

/// State of [QuailScanner]: lifecycle, animation, feedback and window.
final class QuailScannerState extends State<QuailScanner>
    with TickerProviderStateMixin {
  late final _phase = AnimationController(vsync: this, duration: _loop);
  late final _success = AnimationController(vsync: this, duration: _flash);
  StreamSubscription<ScanEvent>? _events;
  Future<void>? _work;
  Rect? _moved;
  String _announced = '';
  late final HintVoice _voice;

  @override
  void initState() {
    super.initState();
    widget.controller.bindLifecycle();
    _events = widget.controller.events.listen(_onEvent);
    _work = widget.autoStart ? widget.controller.start() : null;
    _voice = hintVoiceFor(this);
  }

  void _onEvent(ScanEvent event) => switch (event) {
    CodeAppeared(:final code) => _work = _found(code),
    _ => null,
  };

  Future<void> _found(TrackedCode code) async {
    await _work;
    if (!mounted) {
      return;
    }
    final read = ScannerStrings.of(context).codeRead;
    setState(() => _announced = code.result.text ?? read);
    await foundFeedback(
      feedback: widget.feedback,
      success: _success,
      controller: widget.controller,
      code: code,
      still: MediaQuery.disableAnimationsOf(context),
      onDetect: widget.onDetect,
    );
  }

  @override
  void dispose() {
    unawaited(_events?.cancel());
    _phase.dispose();
    _success.dispose();
    _voice.dispose();
    super.dispose();
  }

  void _pick() => _work = widget.onPickImage?.call().then(
    (b) => b == null ? null : widget.controller.readImage(b),
  );

  @override
  Widget build(BuildContext context) {
    final motion = !MediaQuery.disableAnimationsOf(context);
    if (motion && !_phase.isAnimating) {
      _phase.repeat();
    }
    return ValueListenableBuilder<ScannerState>(
      valueListenable: widget.controller.state,
      builder: (context, state, _) => switch (state) {
        ScannerRunning() || ScannerPaused() => ScannerLayers(
          scanner: widget,
          phase: _phase,
          success: _success,
          motion: motion,
          moved: _moved,
          onMoved: (rect) => setState(() => _moved = rect),
          announced: _announced,
        ),
        _ =>
          widget.stateBuilder?.call(context, state) ??
              ScannerMessage(
                state,
                onRetry: () => _work = widget.controller.start(),
                onPick: widget.onPickImage == null ? null : _pick,
              ),
      },
    );
  }
}
