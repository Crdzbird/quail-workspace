import 'package:flutter/foundation.dart';
import 'package:quail/quail.dart';

/// What each scan hint asks of the person scanning (ADR 0036), shown and
/// spoken by the scanner.
@immutable
final class ScanHintStrings {
  /// Creates the lines; the defaults are English.
  const factory({
    String moveCloser,
    String moveBack,
    String holdSteady,
    String moreLight,
    String reduceGlare,
    String tiltLess,
    String tryOtherLens,
  }) = ScanHintStrings._;

  const new _({
    this.moveCloser = 'Move closer',
    this.moveBack = 'Move back',
    this.holdSteady = 'Hold steady',
    this.moreLight = 'More light needed',
    this.reduceGlare = 'Reduce glare',
    this.tiltLess = 'Tilt less',
    this.tryOtherLens = 'Try another camera',
  });

  /// For [ScanHint.moveCloser].
  final String moveCloser;

  /// For [ScanHint.moveBack].
  final String moveBack;

  /// For [ScanHint.holdSteady].
  final String holdSteady;

  /// For [ScanHint.moreLight].
  final String moreLight;

  /// For [ScanHint.reduceGlare].
  final String reduceGlare;

  /// For [ScanHint.tiltLess].
  final String tiltLess;

  /// For [ScanHint.tryOtherLens].
  final String tryOtherLens;

  /// The line for [hint].
  String of(ScanHint hint) => switch (hint) {
    ScanHint.moveCloser => moveCloser,
    ScanHint.moveBack => moveBack,
    ScanHint.holdSteady => holdSteady,
    ScanHint.moreLight => moreLight,
    ScanHint.reduceGlare => reduceGlare,
    ScanHint.tiltLess => tiltLess,
    ScanHint.tryOtherLens => tryOtherLens,
  };
}
