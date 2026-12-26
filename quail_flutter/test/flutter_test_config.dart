import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'helpers/tolerant_comparator.dart';

/// Lets goldens differ in 0.1% of their pixels: Windows anti-aliases a few
/// edge pixels differently from macOS and Linux.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final base = goldenFileComparator;
  if (base is LocalFileComparator) {
    goldenFileComparator = TolerantComparator(
      base.basedir.resolve('flutter_test_config.dart'),
      tolerance: 0.001,
    );
  }
  await testMain();
}
