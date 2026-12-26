import 'package:quail_flutter/src/scanner/strings/scan_hint_strings.dart';
import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';

export 'package:quail_flutter/src/scanner/strings/translations_german.dart';

/// Portuguese.
const ScannerStrings portuguese = ScannerStrings(
  cameraOff: 'A câmera está desligada.',
  permissionNeeded: 'É necessário acesso à câmera para ler códigos.',
  permissionOff:
      'O acesso à câmera está desativado. Ative-o em Ajustes e tente '
      'novamente.',
  restricted: 'O acesso à câmera está restrito neste dispositivo.',
  noCamera: 'Nenhuma câmera encontrada.',
  cameraFailed: 'Não foi possível iniciar a câmera.',
  starting: 'Iniciando a câmera',
  tryAgain: 'Tentar novamente',
  pickImage: 'Escolher uma imagem',
  torchOn: 'Ligar lanterna',
  torchOff: 'Desligar lanterna',
  switchCamera: 'Trocar de câmera',
  codeRead: 'Código lido',
  hints: ScanHintStrings(
    moveCloser: 'Aproxime-se',
    moveBack: 'Afaste-se',
    holdSteady: 'Mantenha firme',
    moreLight: 'Mais luz',
    reduceGlare: 'Reduza os reflexos',
    tiltLess: 'Incline menos',
    tryOtherLens: 'Tente outra câmera',
  ),
);

/// Italian.
const ScannerStrings italian = ScannerStrings(
  cameraOff: 'La fotocamera è spenta.',
  permissionNeeded: "Per scansionare i codici serve l'accesso alla fotocamera.",
  permissionOff:
      "L'accesso alla fotocamera è disattivato. Attivalo nelle Impostazioni "
      'e riprova.',
  restricted: "L'accesso alla fotocamera è limitato su questo dispositivo.",
  noCamera: 'Nessuna fotocamera trovata.',
  cameraFailed: 'Impossibile avviare la fotocamera.',
  starting: 'Avvio della fotocamera',
  tryAgain: 'Riprova',
  pickImage: "Scegli un'immagine",
  torchOn: 'Accendi la torcia',
  torchOff: 'Spegni la torcia',
  switchCamera: 'Cambia fotocamera',
  codeRead: 'Codice letto',
  hints: ScanHintStrings(
    moveCloser: 'Avvicinati',
    moveBack: 'Allontanati',
    holdSteady: 'Tieni fermo',
    moreLight: 'Più luce',
    reduceGlare: 'Riduci i riflessi',
    tiltLess: 'Inclina meno',
    tryOtherLens: "Prova un'altra fotocamera",
  ),
);
