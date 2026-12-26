@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_web/quail_web.dart';
import 'package:web/web.dart' as web;

web.DataTransfer _files(Map<String, String> files) {
  final dt = web.DataTransfer();
  for (final MapEntry(key: name, value: type) in files.entries) {
    final bytes = Uint8List.fromList(name.codeUnits);
    dt.items.add(
      web.File(
        <web.BlobPart>[bytes.toJS].toJS,
        name,
        web.FilePropertyBag(type: type),
      ),
    );
  }
  return dt;
}

void main() {
  test('pasted and dropped images arrive, other files do not', () async {
    final got = <String>[];
    final done = Completer<void>();
    final sub = QuailWeb.pageImages().listen((bytes) {
      got.add(String.fromCharCodes(bytes));
      if (got.length == 2) {
        done.complete();
      }
    });
    web.window
      ..dispatchEvent(
        web.ClipboardEvent(
          'paste',
          web.ClipboardEventInit(
            clipboardData: _files({'pasted.png': 'image/png'}),
          ),
        ),
      )
      ..dispatchEvent(
        web.DragEvent(
          'drop',
          web.DragEventInit(
            dataTransfer: _files({
              'notes.txt': 'text/plain',
              'dropped.jpg': 'image/jpeg',
            }),
            cancelable: true,
          ),
        ),
      );
    await done.future.timeout(const Duration(seconds: 5));
    expect(got..sort(), ['dropped.jpg', 'pasted.png']);
    await sub.cancel();
  });
}
