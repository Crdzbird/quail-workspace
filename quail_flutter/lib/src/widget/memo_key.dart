import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/scene_key.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// The scene key of [widget] drawn with [logo], and the same key without
/// the logo's measured artwork (ADR 0031).
({Object key, Object base}) memoKeys(QuailCode widget, QrLogo? logo) {
  Object keyOf(QrLogo? l) => sceneKey(
    data: widget.data,
    options: widget.encodeOptions,
    style: widget.style,
    logo: l,
    autoRaiseEcc: widget.logo?.autoRaiseEcc ?? true,
  );
  return (key: keyOf(logo), base: keyOf(logo?.withArtwork(null)));
}
