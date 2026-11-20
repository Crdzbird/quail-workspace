import 'package:quail/src/source/qr_lens.dart';

/// A source with more than one lens or camera.
abstract interface class LensControl {
  /// The lenses that can be selected.
  List<QrLens> get lenses;

  /// The lens in use.
  QrLens get lens;

  /// Switches to [lens], one of [lenses].
  Future<void> selectLens(QrLens lens);
}
