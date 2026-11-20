import 'dart:io';

/// The text of [path], relative to the package root.
Future<String> readTestText(String path) => File(path).readAsString();
