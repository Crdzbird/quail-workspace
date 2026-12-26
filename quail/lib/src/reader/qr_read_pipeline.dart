import 'package:quail/src/api/items_key.dart';
import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/reader/qr_binarizer.dart';
import 'package:quail/src/reader/qr_format.dart';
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
final class QrReadPipeline with KeyedValue {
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

  /// A cheap pass, then every zxing-cpp pass (rotation, inversion, more
  /// binarization) when the cheap pass read nothing. No second chance: on
  /// frames without a code it would take several times as long.
  static const QrReadPipeline balanced = QrReadPipeline([
    _quick,
    QrReadOptions(secondChance: false),
  ], measureQuality: true);

  /// Like [balanced] with the second chance in the full pass, for live
  /// scanning of styled codes (custom eyes, dots, logos). Costs about 11 ms
  /// more per frame without a code on desktop hardware.
  static const QrReadPipeline styled = QrReadPipeline([
    _quick,
    QrReadOptions(),
  ], measureQuality: true);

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

  /// A copy whose passes read [formats], such as
  /// `{QrFormat.qrCode, QrFormat.dataMatrix}` (ADR 0043).
  QrReadPipeline withFormats(Set<QrFormat> formats) => QrReadPipeline(
    [for (final p in passes) p.withFormats(formats)],
    budget: budget,
    escalateOnDetection: escalateOnDetection,
    measureQuality: measureQuality,
  );

  @override
  Object get valueKey =>
      (ItemsKey(passes), budget, escalateOnDetection, measureQuality);
}
