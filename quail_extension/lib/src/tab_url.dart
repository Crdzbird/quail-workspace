import 'dart:js_interop';

import 'package:web/web.dart' as web;

extension type _Tab._(JSObject _) implements JSObject {
  external String? get url;
}

@JS('chrome.tabs.query')
external JSPromise<JSArray<_Tab>> _query(JSObject info);

@JS('chrome.tabs')
external JSObject? get _tabs;

/// The URL of the active tab, which the `activeTab` permission grants
/// while the popup is open. Outside an extension (a local preview) it is
/// the page's `url` query parameter, or an example address.
Future<String> activeTabUrl() async {
  if (_tabs == null) {
    final uri = Uri.parse(web.window.location.href);
    return uri.queryParameters['url'] ?? 'https://example.com/';
  }
  final info = {'active': true, 'currentWindow': true}.jsify()! as JSObject;
  final tabs = (await _query(info).toDart).toDart;
  return tabs.isEmpty ? 'https://example.com/' : tabs.first.url ?? '';
}
