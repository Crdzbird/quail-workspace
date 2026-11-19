import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/src/motion/module_shaders.dart';

/// Loads the module field shader under this package's own asset key.
Future<void> loadTestShaders(WidgetTester tester) async {
  moduleShaderKey = 'shaders/quail_modules.frag';
  await tester.runAsync(loadModuleProgram);
  expect(moduleProgram, isNotNull);
}
