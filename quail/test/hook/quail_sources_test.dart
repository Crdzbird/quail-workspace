@TestOn('vm')
library;

import 'package:quail/src/build_hook/quail_sources.dart';
import 'package:test/test.dart';

void main() {
  test('the core and reader sources all have different file names', () {
    final root = Uri.directory('.');
    final sources = [...coreSources(root), ...sourcesIn(root, 'reader')];
    expect(uniqueNames(sources), sources);
  });

  test('two sources with one file name are refused', () {
    expect(
      () => uniqueNames(['src/geometry/patterns.cpp', 'src/a/Patterns.cpp']),
      throwsStateError,
    );
  });
}
