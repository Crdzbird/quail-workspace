import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/quail_scanner.dart';
import 'package:quail_flutter/src/scanner/scanner_feedback.dart';
import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';

/// Speaks scan hints as they appear (ADR 0041): each new hint is announced
/// to the screen reader in the scanner's language, at most once per
/// [quiet], with a light haptic tick.
final class HintVoice {
  /// Listens to [hints]; [context] is null once the scanner is gone.
  factory(
    ValueListenable<Set<ScanHint>> hints,
    BuildContext? Function() context,
    ScannerFeedback Function() feedback, {
    Duration quiet,
  }) = HintVoice._;

  new _(
    this.hints,
    this.context,
    this.feedback, {
    this.quiet = const Duration(seconds: 2),
  }) {
    hints.addListener(_changed);
  }

  /// The debounced hints.
  final ValueListenable<Set<ScanHint>> hints;

  /// Where to read the language, direction and screen reader state.
  final BuildContext? Function() context;

  /// Whether to speak and vibrate.
  final ScannerFeedback Function() feedback;

  /// Least time between two announcements.
  final Duration quiet;

  final Stopwatch _since = Stopwatch();
  Set<ScanHint> _last = const {};

  void _changed() {
    final now = hints.value;
    final fresh = now.difference(_last);
    _last = now;
    final ctx = context();
    final f = feedback();
    if (ctx == null || fresh.isEmpty) {
      return;
    }
    final speak = f.speakHints ?? MediaQuery.accessibleNavigationOf(ctx);
    if (!speak || (_since.isRunning && _since.elapsed < quiet)) {
      return;
    }
    _since
      ..reset()
      ..start();
    final lines = ScannerStrings.of(ctx).hints;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(ctx),
        fresh.map(lines.of).join('. '),
        Directionality.maybeOf(ctx) ?? TextDirection.ltr,
      ),
    );
    unawaited(f.haptics ? HapticFeedback.selectionClick() : null);
  }

  /// Stops listening.
  void dispose() => hints.removeListener(_changed);
}

/// The voice of the scanner whose state is [scanner].
HintVoice hintVoiceFor(State<QuailScanner> scanner) => HintVoice(
  scanner.widget.controller.hints,
  () => scanner.mounted ? scanner.context : null,
  () => scanner.widget.feedback,
);
