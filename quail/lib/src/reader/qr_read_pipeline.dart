import 'package:meta/meta.dart';
import 'package:quail/src/reader/qr_binarizer.dart';
import 'package:quail/src/reader/qr_read_options.dart';

const QrReadOptions _quick = QrReadOptions(
  tryHarder: false,
  tryRotate: false,
  tryInvert: false,
  secondChance: false,
);

/// One or more reader passes run in order until one decodes (R15).
///
/// With [escalateOnDetection], a later pass runs only when an earlier pass
/// saw a symbol it could not decode, and only while the frame has spent
/// less than [budget].
@immutable
final class QrReadPipeline {
  /// Creates a pipeline.
  const factory(
    List<QrReadOptions> passes, {
    Duration budget,
    bool escalateOnDetection,
    bool measureQuality,
  }) = QrReadPipeline._;

  const new _(
    this.passes, {
    this.budget = const Duration(milliseconds: 40),
    this.escalateOnDetection = false,
    this.measureQuality = false,
  });

  /// One cheap pass for live camera frames.
  static const QrReadPipeline fast = QrReadPipeline([_quick]);

  /// A cheap pass, then a full pass when a code was seen but not read.
  static const QrReadPipeline balanced = QrReadPipeline(
    [_quick, QrReadOptions()],
    escalateOnDetection: true,
    measureQuality: true,
  );

  /// Every zxing-cpp pass in one go.
  static const QrReadPipeline thorough = QrReadPipeline([QrReadOptions()]);

  /// For still images: full passes with each binarizer, no time budget.
  static const QrReadPipeline stillImage = QrReadPipeline([
    QrReadOptions(maxSymbols: 16),
    QrReadOptions(maxSymbols: 16, binarizer: QrBinarizer.globalHistogram),
    QrReadOptions(maxSymbols: 16, binarizer: QrBinarizer.fixedThreshold),
  ], budget: Duration(seconds: 10));

  /// Passes in order; at least one.
  final List<QrReadOptions> passes;

  /// Time after which no further pass starts.
  final Duration budget;

  /// Escalate only when a symbol was detected but not decoded.
  final bool escalateOnDetection;

  /// Measure frame quality for scan hints (R18).
  final bool measureQuality;
}
