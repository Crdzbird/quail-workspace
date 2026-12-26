import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';
import 'package:quail_flutter/src/scanner/strings/translations_romance.dart';

/// The built-in languages by language code (ADR 0036).
const Map<String, ScannerStrings> translations = {
  'en': ScannerStrings(),
  'es': spanish,
  'fr': french,
  'pt': portuguese,
  'it': italian,
  'de': german,
};
