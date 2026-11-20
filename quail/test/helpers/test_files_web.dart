import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// The text of [path], relative to the package root, from the test server.
Future<String> readTestText(String path) async {
  final page = Uri.base.path;
  final root = page.substring(0, page.lastIndexOf('/test/'));
  final url = Uri.base.replace(path: '$root/$path').toString();
  final response = await web.window.fetch(url.toJS).toDart;
  if (!response.ok) {
    throw StateError('Could not fetch $url: ${response.status}');
  }
  return (await response.text().toDart).toDart;
}
