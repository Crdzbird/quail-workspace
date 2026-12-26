import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/icons/icon_image.dart';
import 'package:quail_flutter/src/icons/qr_icon.dart';
import 'package:quail_flutter/src/label/text_image.dart';

const TextStyle _labelStyle = TextStyle(
  fontSize: 64,
  fontWeight: FontWeight.w800,
  color: Color(0xFF000000),
);

/// A logo image placed by the error-correction-aware solver (R5).
final class QuailLogo {
  /// Creates a logo of [image] laid out by [spec].
  const factory({
    required ImageProvider image,
    required QrLogo spec,
    bool autoRaiseEcc,
    bool followArtwork,
    bool tint,
  }) = QuailLogo._;

  /// Words carved into the code (ADR 0034): [text] in [style], [share] of
  /// the symbol's width wide, in the data brush unless [tint] is false. The
  /// modules wrap the glyphs, and the solver keeps the code readable.
  factory text(
    String text, {
    TextStyle style = _labelStyle,
    double share = 0.4,
    bool tint = true,
  }) {
    final image = TextImage(text, style: style);
    final box = image.layout();
    final aspect = box.height / box.width;
    box.dispose();
    return QuailLogo._(
      image: image,
      spec: QrLogo.share(share, aspect: aspect),
      tint: tint,
    );
  }

  /// A drawn [icon] in the middle (ADR 0040), [share] of the symbol's
  /// width, in the data brush unless [tint] is false.
  factory icon(QrIcon icon, {double share = 0.22, bool tint = true}) =>
      QuailLogo._(
        image: IconImage(icon),
        spec: QrLogo.share(share, shape: LogoShape.circle),
        tint: tint,
      );

  /// The Swiss cross of a Swiss QR-bill: 7 mm in a 46 mm code, square and
  /// untinted (ADR 0049).
  factory swissCross() => const QuailLogo._(
    image: IconImage(QrIcon.swissCross),
    spec: QrLogo.share(7 / 46),
  );

  const new _({
    required this.image,
    required this.spec,
    this.autoRaiseEcc = true,
    this.followArtwork = true,
    this.tint = false,
  });

  /// The icon of what [data] holds (`QrIcon.forContent`), or null when it
  /// has none.
  static QuailLogo? forContent(String data, {double share = 0.22}) =>
      switch (QrIcon.forContent(data)) {
        final i? => QuailLogo.icon(i, share: share),
        null => null,
      };

  /// The logo artwork.
  final ImageProvider image;

  /// Size, shape, padding, centre and budget.
  final QrLogo spec;

  /// Raise the error correction level until the logo fits before shrinking
  /// it.
  final bool autoRaiseEcc;

  /// Clear only the modules around the visible part of [image], so the
  /// code wraps the artwork (ADR 0031). Until the image is decoded, and
  /// when false, the whole shape of [spec] is cleared.
  final bool followArtwork;

  /// Paint the artwork in the data brush, keeping only its alpha, so a
  /// one-colour logo takes the code's colour or gradient.
  final bool tint;
}
