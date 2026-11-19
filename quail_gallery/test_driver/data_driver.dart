import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

/// Writes each test's reported data to `build/<key>.json`.
Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    for (final MapEntry(:key, :value) in (data ?? const {}).entries) {
      await File('build/$key.json')
          .writeAsString(const JsonEncoder.withIndent('  ').convert(value));
    }
  },
);
