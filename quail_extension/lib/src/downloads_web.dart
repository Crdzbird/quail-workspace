import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

web.Blob _blob(Uint8List bytes, String type) =>
    web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: type));

/// Saves [bytes] as [name] through the browser's download prompt.
void download(String name, String type, Uint8List bytes) {
  final url = web.URL.createObjectURL(_blob(bytes, type));
  (web.document.createElement('a') as web.HTMLAnchorElement)
    ..href = url
    ..download = name
    ..click();
  web.URL.revokeObjectURL(url);
}

/// Puts PNG [bytes] on the clipboard.
Future<void> copyPng(Uint8List bytes) async {
  final item = web.ClipboardItem(
    {'image/png': _blob(bytes, 'image/png')}.jsify()! as JSObject,
  );
  await web.window.navigator.clipboard.write([item].toJS).toDart;
}
