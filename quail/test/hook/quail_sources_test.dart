@TestOn('vm')
library;

import 'package:test/test.dart';

import '../../hook/src/quail_sources.dart';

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
