import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

void _emit(web.FileList? files, StreamController<Uint8List> out) {
  final count = files?.length ?? 0;
  for (var i = 0; i < count; i++) {
    final file = files!.item(i);
    if (file == null || !file.type.startsWith('image/')) {
      continue;
    }
    unawaited(
      file.arrayBuffer().toDart.then((b) {
        if (!out.isClosed) {
          out.add(b.toDart.asUint8List());
        }
      }),
    );
  }
}

/// Images pasted into or dropped onto the page, as encoded bytes, while
/// the stream has a listener.
Stream<Uint8List> pageImages() {
  late final StreamController<Uint8List> out;
  final paste = ((web.ClipboardEvent e) {
    _emit(e.clipboardData?.files, out);
  }).toJS;
  final over = ((web.DragEvent e) => e.preventDefault()).toJS;
  final drop = ((web.DragEvent e) {
    e.preventDefault();
    _emit(e.dataTransfer?.files, out);
  }).toJS;
  out = StreamController(
    onListen: () => web.window
      ..addEventListener('paste', paste)
      ..addEventListener('dragover', over)
      ..addEventListener('drop', drop),
    onCancel: () => web.window
      ..removeEventListener('paste', paste)
      ..removeEventListener('dragover', over)
      ..removeEventListener('drop', drop),
  );
  return out.stream;
}
