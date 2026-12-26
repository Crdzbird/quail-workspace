import 'package:meta/meta.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/sticker/qr_sticker_reason.dart';
import 'package:quail/src/sticker/sticker_reasons.dart';

/// A sticker-swap warning for a photo of a code (ADR 0074): whether the
/// code seems stuck over another one, a common phishing trick on posters,
/// parking meters and menus. Tuned on synthetic images only; a clean check
/// does not prove a code genuine.
@immutable
final class QrStickerCheck {
  /// Checks the largest code in [photo].
  factory of(FrameView photo) {
    final (:text, :reasons) = stickerReasons(photo);
    return QrStickerCheck._(text, reasons);
  }

  const new _(this.text, this.reasons);

  /// The payload of the code checked, or null when none decoded.
  final String? text;

  /// The evidence found, empty when none.
  final Set<QrStickerReason> reasons;

  /// The risk that the code was stuck over another, 0 to 1: one minus
  /// the chance that every reason is innocent, each reason's weight taken
  /// as its chance of meaning a swap.
  double get risk => 1 - reasons.fold(1, (keep, r) => keep * (1 - r.weight));

  /// Whether to warn the person before they act on the code: a risk of
  /// 0.5 or more.
  bool get warn => risk >= 0.5;

  /// Whether no evidence was found.
  bool get clean => reasons.isEmpty;
}
