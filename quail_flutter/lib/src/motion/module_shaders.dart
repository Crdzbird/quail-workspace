import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Asset key of the module field shader. Tests and benchmarks of this
/// package set it to the key without the `packages/quail_flutter/` prefix.
String moduleShaderKey = 'packages/quail_flutter/shaders/quail_modules.frag';

Future<FragmentProgram?>? _loading;

/// The loaded module field program, or null until [loadModuleProgram]
/// completes (or when it failed; the painter then cross-fades instead).
FragmentProgram? moduleProgram;

/// Loads the module field program once.
Future<FragmentProgram?> loadModuleProgram() => _loading ??= _load();

Future<FragmentProgram?> _load() async {
  try {
    return moduleProgram = await FragmentProgram.fromAsset(moduleShaderKey);
  } on Object catch (e) {
    debugPrint('quail: module shader unavailable ($e); using cross-fades.');
    return null;
  }
}

/// Forgets the loaded program so the next load reads [moduleShaderKey].
@visibleForTesting
void resetModuleProgram() {
  _loading = null;
  moduleProgram = null;
}
