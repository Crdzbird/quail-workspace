import 'package:quail/src/reader/scan_hint.dart';

/// Why a photo of a code fails to read, or what brings it close to
/// failing (ADR 0072), with the fix to tell the person and the scan hint
/// that asks for the same thing, if there is one.
enum QrProblem {
  /// No code was found at all.
  notFound(
    'Fill more of the frame with the code and keep all four corners in '
    'view.',
  ),

  /// The modules are too few camera pixels across.
  tooSmall(
    'Move closer or zoom in, or print the code larger, so each module '
    'covers more camera pixels.',
    ScanHint.moveCloser,
  ),

  /// The photo is out of focus or shaken.
  blurry(
    'Hold the phone steady and let it focus; if it is very close, step '
    'back a little.',
    ScanHint.holdSteady,
  ),

  /// Too little light reaches the code.
  dim('Add light or turn on the torch.', ScanHint.moreLight),

  /// The ink is too close to the paper in brightness.
  lowContrast('Print with darker ink on lighter paper.'),

  /// A reflection or a shadow hides part of the code.
  glare(
    'Tilt the code or move the light so no reflection or shadow falls '
    'across it.',
    ScanHint.reduceGlare,
  ),

  /// The code is seen at a steep angle.
  tilted('Hold the phone square to the code.', ScanHint.tiltLess),

  /// Light modules on a dark background.
  inverted(
    'Print the code dark on a light background: many scanners do not '
    'read light-on-dark codes.',
  ),

  /// The code is a mirror image.
  mirrored(
    'Print the code the right way round, or scan it from the front '
    'rather than through glass: many scanners do not read mirror images.',
  ),

  /// Modules are scratched, stained or covered.
  damaged(
    'Part of the code is damaged or covered: reprint it, or use a higher '
    'error correction level.',
  );

  new(this.fix, [this.hint]);

  /// The fix, as a plain sentence for the person scanning or printing.
  final String fix;

  /// The scan hint asking for the same thing, or null when the fix is
  /// about the print rather than the camera.
  final ScanHint? hint;
}
