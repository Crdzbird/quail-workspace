import 'test_files_vm.dart'
    if (dart.library.js_interop) 'test_files_web.dart'
    as platform;

/// The lines of [path] (relative to the package root), read from disk on
/// the VM and over HTTP from the test server in a browser.
Future<List<String>> readTestLines(String path) async => [
  for (final line in (await platform.readTestText(path)).split('\n'))
    if (line.trim().isNotEmpty) line,
];
