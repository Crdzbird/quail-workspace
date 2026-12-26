import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Golden comparisons that allow [tolerance] of the pixels (0 to 1) to
/// differ, for anti-aliasing that varies between platforms.
final class TolerantComparator extends LocalFileComparator {
  /// Creates a comparator for the test at [testFile].
  factory(Uri testFile, {required double tolerance}) = TolerantComparator._;

  new _(super.testFile, {required this.tolerance});

  /// Largest share of differing pixels that still matches.
  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
