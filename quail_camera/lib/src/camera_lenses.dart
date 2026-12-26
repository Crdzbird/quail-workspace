import 'package:camera/camera.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// [camera] as a lens.
QrLens lensOf(CameraDescription camera) => QrLens(
  camera.name,
  facing: switch (camera.lensDirection) {
    CameraLensDirection.back => QrLensFacing.back,
    CameraLensDirection.front => QrLensFacing.front,
    CameraLensDirection.external => QrLensFacing.external,
  },
  type: switch (camera.lensType) {
    CameraLensType.wide => QrLensType.wide,
    CameraLensType.telephoto => QrLensType.telephoto,
    CameraLensType.ultraWide => QrLensType.ultraWide,
    CameraLensType.unknown => QrLensType.unknown,
  },
);

/// The camera to start with (ADR 0019): a wide lens facing [facing] where
/// the platform reports lens types, else the first facing [facing], else
/// the first camera.
CameraDescription preferredCamera(
  List<CameraDescription> cameras,
  QrLensFacing facing,
) {
  final facingOnes = cameras.where((c) => lensOf(c).facing == facing);
  return facingOnes
          .where((c) => c.lensType == CameraLensType.wide)
          .firstOrNull ??
      facingOnes.firstOrNull ??
      cameras.first;
}

/// The scanner failure for a camera error (ADR 0019), or null when the
/// error is not about access.
ScannerFailure? failureOf(CameraException error) => switch (error.code) {
  'CameraAccessDenied' => const CameraPermissionDenied(),
  'CameraAccessDeniedWithoutPrompt' => const CameraPermissionDenied(
    canAsk: false,
  ),
  'CameraAccessRestricted' => const CameraRestricted(),
  _ => null,
};
