import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/scanner/quail_scanner.dart';
import 'package:quail_flutter/src/scanner/strings/scan_hint_strings.dart';
import 'package:quail_flutter/src/scanner/strings/translations.dart';

/// Every line the scanner shows or speaks (ADR 0036). The defaults are
/// English; override any of them, or start from a built-in language with
/// `ScannerStrings.forLocale`.
@immutable
final class ScannerStrings {
  /// Creates the lines.
  const factory({
    String cameraOff,
    String permissionNeeded,
    String permissionOff,
    String restricted,
    String noCamera,
    String cameraFailed,
    String starting,
    String tryAgain,
    String pickImage,
    String torchOn,
    String torchOff,
    String switchCamera,
    String zoom,
    String codeRead,
    ScanHintStrings hints,
  }) = ScannerStrings._;

  const new _({
    this.cameraOff = 'The camera is off.',
    this.permissionNeeded = 'Camera access is needed to scan codes.',
    this.permissionOff =
        'Camera access is off. Turn it on in Settings, then try again.',
    this.restricted = 'Camera access is restricted on this device.',
    this.noCamera = 'No camera was found.',
    this.cameraFailed = 'The camera could not start.',
    this.starting = 'Starting the camera',
    this.tryAgain = 'Try again',
    this.pickImage = 'Pick an image',
    this.torchOn = 'Torch on',
    this.torchOff = 'Torch off',
    this.switchCamera = 'Switch camera',
    this.zoom = 'Zoom',
    this.codeRead = 'Code read',
    this.hints = const ScanHintStrings(),
  });

  /// The built-in lines for [locale]'s language: English, Spanish, French,
  /// German, Portuguese or Italian; English for any other.
  factory forLocale(Locale? locale) =>
      translations[locale?.languageCode] ?? const ScannerStrings();

  /// The lines of the nearest scanner, else those of the app's locale.
  factory of(BuildContext context) =>
      context.findAncestorWidgetOfExactType<QuailScanner>()?.strings ??
      ScannerStrings.forLocale(Localizations.maybeLocaleOf(context));

  /// When the scanner is stopped.
  final String cameraOff;

  /// When camera access can still be asked for.
  final String permissionNeeded;

  /// When camera access was refused and only Settings can grant it.
  final String permissionOff;

  /// When the device does not allow camera access.
  final String restricted;

  /// When there is no camera.
  final String noCamera;

  /// When the camera fails to start.
  final String cameraFailed;

  /// While the camera starts.
  final String starting;

  /// The retry button.
  final String tryAgain;

  /// The button that reads an image instead.
  final String pickImage;

  /// The button that turns the torch on.
  final String torchOn;

  /// The button that turns the torch off.
  final String torchOff;

  /// The button that switches cameras.
  final String switchCamera;

  /// The zoom slider's name.
  final String zoom;

  /// Announced when a code without text is read.
  final String codeRead;

  /// The scan hints.
  final ScanHintStrings hints;
}
