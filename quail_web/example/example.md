# quail_web example

Load the core once, before the first code is drawn. On Android, iOS and
desktop the call returns at once, so the same `main` works everywhere.

```dart
import 'package:flutter/widgets.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_web/quail_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QuailWeb.ensureInitialized();
  runApp(
    const Center(
      child: SizedBox(
        width: 280,
        height: 280,
        child: QuailCode(data: 'https://pub.dev/packages/quail_web'),
      ),
    ),
  );
}
```
