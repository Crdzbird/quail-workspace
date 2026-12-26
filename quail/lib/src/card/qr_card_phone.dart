import 'package:meta/meta.dart';

/// A simulated phone camera for the test card (ADR 0083): how many camera
/// pixels fall on a millimetre of paper, how far out of focus it is and
/// how noisy its sensor is.
@immutable
final class QrCardPhone {
  /// Creates a phone.
  const factory({required double pixelsPerMm, double focusMm, double noise}) =
      QrCardPhone._;

  const new _({required this.pixelsPerMm, this.focusMm = 0, this.noise = 2});

  /// A good phone held close: sharp, fine and quiet.
  static const QrCardPhone good = QrCardPhone(pixelsPerMm: 14, focusMm: 0.03);

  /// An average phone at arm's length.
  static const QrCardPhone fair = QrCardPhone(
    pixelsPerMm: 8,
    focusMm: 0.08,
    noise: 6,
  );

  /// An old phone in poor light.
  static const QrCardPhone poor = QrCardPhone(
    pixelsPerMm: 5,
    focusMm: 0.15,
    noise: 12,
  );

  /// Camera pixels per millimetre of paper, at most 20.
  final double pixelsPerMm;

  /// Lens blur: the spread of a Gaussian, in millimetres of paper.
  final double focusMm;

  /// Sensor noise in grey levels.
  final double noise;
}
