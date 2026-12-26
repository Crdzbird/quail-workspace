# quail_web

Runs [quail_flutter](https://pub.dev/packages/quail_flutter) and
[quail](https://pub.dev/packages/quail) in Flutter web apps. It holds the C++
core compiled to WebAssembly (about 270 KB compressed) and the Worker that
keeps the QR reader off the UI thread.

```yaml
dependencies:
  quail_flutter: ^0.1.0-dev.2
  quail_web: ^0.1.0-dev.2
```

Load it once, before the first code is drawn:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QuailWeb.ensureInitialized();
  runApp(const MyApp());
}
```

On Android, iOS and desktop the call returns at once. Nothing is fetched
from another server: the files are assets of your app. A content security
policy needs `'wasm-unsafe-eval'` in `script-src`.

Use the same version of `quail_web` and `quail`: the WebAssembly file is
built from that version of the core.

## License

Apache-2.0. The module includes
[zxing-cpp](https://github.com/zxing-cpp/zxing-cpp), also Apache-2.0.
