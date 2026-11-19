import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/logo_fit.dart';

/// The native part of a scene: the encoded code, the fitted logo and the
/// geometry. It holds only Dart data, so it can cross isolates.
typedef ScenePlan = ({LogoFit fit, QrGeometry geometry});

/// Encodes [data], fits [logo] and builds the geometry. Safe to run in a
/// background isolate.
ScenePlan planScene({
  required String data,
  EncodeOptions encodeOptions = const EncodeOptions(),
  QrStyle style = const QrStyle(),
  QrLogo? logo,
  bool autoRaiseEcc = true,
}) {
  final fit = fitLogo(data, encodeOptions, logo, autoRaiseEcc: autoRaiseEcc);
  final geometry = QrRenderer(style: style)
      .geometry(fit.code, hidden: fit.solution?.hidden);
  return (fit: fit, geometry: geometry);
}
