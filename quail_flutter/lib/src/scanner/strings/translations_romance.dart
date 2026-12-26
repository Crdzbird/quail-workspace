import 'package:quail_flutter/src/scanner/strings/scan_hint_strings.dart';
import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';

export 'package:quail_flutter/src/scanner/strings/translations_more.dart';

/// Spanish.
const ScannerStrings spanish = ScannerStrings(
  cameraOff: 'La cámara está apagada.',
  permissionNeeded: 'Se necesita acceso a la cámara para escanear códigos.',
  permissionOff:
      'El acceso a la cámara está desactivado. Actívalo en Ajustes y vuelve '
      'a intentarlo.',
  restricted: 'El acceso a la cámara está restringido en este dispositivo.',
  noCamera: 'No se encontró ninguna cámara.',
  cameraFailed: 'No se pudo iniciar la cámara.',
  starting: 'Iniciando la cámara',
  tryAgain: 'Reintentar',
  pickImage: 'Elegir una imagen',
  torchOn: 'Encender linterna',
  torchOff: 'Apagar linterna',
  switchCamera: 'Cambiar de cámara',
  codeRead: 'Código leído',
  hints: ScanHintStrings(
    moveCloser: 'Acércate',
    moveBack: 'Aléjate',
    holdSteady: 'Mantén el teléfono quieto',
    moreLight: 'Hace falta más luz',
    reduceGlare: 'Reduce los reflejos',
    tiltLess: 'Inclina menos el teléfono',
    tryOtherLens: 'Prueba con otra cámara',
  ),
);

/// French.
const ScannerStrings french = ScannerStrings(
  cameraOff: 'La caméra est éteinte.',
  permissionNeeded:
      "L'accès à la caméra est nécessaire pour scanner les codes.",
  permissionOff:
      "L'accès à la caméra est désactivé. Activez-le dans les Réglages, puis "
      'réessayez.',
  restricted: "L'accès à la caméra est restreint sur cet appareil.",
  noCamera: 'Aucune caméra trouvée.',
  cameraFailed: "La caméra n'a pas pu démarrer.",
  starting: 'Démarrage de la caméra',
  tryAgain: 'Réessayer',
  pickImage: 'Choisir une image',
  torchOn: 'Allumer la lampe',
  torchOff: 'Éteindre la lampe',
  switchCamera: 'Changer de caméra',
  codeRead: 'Code lu',
  hints: ScanHintStrings(
    moveCloser: 'Rapprochez-vous',
    moveBack: 'Reculez',
    holdSteady: 'Ne bougez pas',
    moreLight: 'Plus de lumière',
    reduceGlare: 'Réduisez les reflets',
    tiltLess: 'Inclinez moins',
    tryOtherLens: 'Essayez une autre caméra',
  ),
);
