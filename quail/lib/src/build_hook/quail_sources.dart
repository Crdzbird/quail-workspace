import 'dart:io';

const List<String> _coreDirectories = [
  'c_api',
  'encoder',
  'roles',
  'geometry',
  'raster',
  'export',
  'solver',
  'analyzer',
];

/// The C++ sources of quail's core, relative to the package [root].
List<String> coreSources(Uri root) => [
  for (final folder in _coreDirectories) ...sourcesIn(root, folder),
];

/// Returns [sources] unchanged, or throws when two of them share a file
/// name: MSVC writes each object as `<name>.obj` in one folder, so the
/// second would overwrite the first and its symbols would go missing.
List<String> uniqueNames(List<String> sources) {
  final seen = <String>{};
  for (final source in sources) {
    final name = source.split('/').last.toLowerCase();
    if (!seen.add(name)) {
      throw StateError('Two quail sources are named $name; rename one.');
    }
  }
  return sources;
}

/// The `.cpp` files in `src/[folder]/`, sorted, relative to [root].
List<String> sourcesIn(Uri root, String folder) {
  final dir = Directory.fromUri(root.resolve('src/$folder/'));
  final names = [
    for (final entity in dir.listSync())
      if (entity.path.endsWith('.cpp')) entity.uri.pathSegments.last,
  ]..sort();
  return [for (final name in names) 'src/$folder/$name'];
}
