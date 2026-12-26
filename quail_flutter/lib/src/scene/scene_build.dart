import 'package:quail/quail.dart';

/// The shape of `buildScene` and `buildSceneInBackground`.
typedef SceneBuild<T> = T Function({
  required String data,
  EncodeOptions encodeOptions,
  QrStyle style,
  QrLogo? logo,
  bool autoRaiseEcc,
});
