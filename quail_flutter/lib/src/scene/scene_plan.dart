import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/fallback_debug.dart';
import 'package:quail_flutter/src/scene/logo_fit.dart';

/// The native part of a scene: the encoded code, the fitted logo and the
/// geometry. It holds only Dart data, so it can cross isolates.
typedef ScenePlan = ({LogoFit fit, QrGeometry geometry});

/// Encodes [data], fits [logo] and builds the geometry. Safe to run in a
/// background isolate.
///
/// On the web without the core (ADR 0023) it draws plain square modules
/// with the style's quiet zone and no logo, and says so once in debug
/// builds.
ScenePlan planScene({
  required String data,
  EncodeOptions encodeOptions = const EncodeOptions(),
  QrStyle style = const QrStyle(),
  QrLogo? logo,
  bool autoRaiseEcc = true,
}) {
  try {
    final fit = fitLogo(data, encodeOptions, logo, autoRaiseEcc: autoRaiseEcc);
    final geometry = QrRenderer(style: style)
        .geometry(fit.code, hidden: fit.solution?.hidden);
    return (fit: fit, geometry: geometry);
  } on CoreUnavailableException catch (e) {
    assert(debugReportFallback(e), 'reports the plain fallback once');
    final fit = fitLogo(data, encodeOptions, null, autoRaiseEcc: false);
    final plain = QrRenderer(style: QrStyle(quietZone: style.quietZone));
    return (fit: fit, geometry: plain.geometry(fit.code));
  }
}
