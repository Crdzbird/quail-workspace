import 'package:quail_flutter/src/scanner/strings/scan_hint_strings.dart';
import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';

/// German.
const ScannerStrings german = ScannerStrings(
  cameraOff: 'Die Kamera ist aus.',
  permissionNeeded: 'Zum Scannen von Codes wird Kamerazugriff benötigt.',
  permissionOff:
      'Der Kamerazugriff ist deaktiviert. Aktiviere ihn in den '
      'Einstellungen und versuche es erneut.',
  restricted: 'Der Kamerazugriff ist auf diesem Gerät eingeschränkt.',
  noCamera: 'Keine Kamera gefunden.',
  cameraFailed: 'Die Kamera konnte nicht gestartet werden.',
  starting: 'Kamera wird gestartet',
  tryAgain: 'Erneut versuchen',
  pickImage: 'Bild auswählen',
  torchOn: 'Taschenlampe an',
  torchOff: 'Taschenlampe aus',
  switchCamera: 'Kamera wechseln',
  codeRead: 'Code gelesen',
  hints: ScanHintStrings(
    moveCloser: 'Näher herangehen',
    moveBack: 'Weiter weg',
    holdSteady: 'Ruhig halten',
    moreLight: 'Mehr Licht',
    reduceGlare: 'Spiegelungen vermeiden',
    tiltLess: 'Weniger neigen',
    tryOtherLens: 'Andere Kamera probieren',
  ),
);
