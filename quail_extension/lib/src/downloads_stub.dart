import 'dart:typed_data';

/// Saving files needs a browser; outside one this throws.
void download(String name, String type, Uint8List bytes) =>
    throw UnsupportedError('Downloads need a browser.');

/// Copying images needs a browser; outside one this throws.
Future<void> copyPng(Uint8List bytes) async =>
    throw UnsupportedError('The clipboard needs a browser.');
