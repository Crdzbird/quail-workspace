import 'dart:convert';
import 'dart:io';

/// The per-format source list of the vendored zxing-cpp.
final class ZxingManifest {
  /// Creates a manifest from already parsed lists.
  const factory({
    required List<String> common,
    required Map<String, List<String>> formats,
  }) = ZxingManifest._;

  const new _({required this.common, required this.formats});

  /// Reads `quail_sources.json` from [root], the vendored zxing-cpp folder.
  factory read(Uri root) {
    final file = File.fromUri(root.resolve('quail_sources.json'));
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final formats = json['formats']! as Map<String, Object?>;
    return ZxingManifest._(
      common: (json['common']! as List<Object?>).cast<String>(),
      formats: {
        for (final entry in formats.entries)
          entry.key: (entry.value! as List<Object?>).cast<String>(),
      },
    );
  }

  /// Sources every format needs, relative to `src/`.
  final List<String> common;

  /// Extra sources per format key, relative to `src/`.
  final Map<String, List<String>> formats;

  /// The sources for [selected], relative to `src/`. Throws on an unknown key.
  List<String> sourcesFor(List<String> selected) {
    final unknown = selected.where((f) => !formats.containsKey(f)).toList();
    if (unknown.isNotEmpty) {
      throw FormatException(
        'Unknown quail formats $unknown; known: ${formats.keys.toList()}.',
      );
    }
    return [...common, for (final f in selected) ...formats[f]!];
  }

  /// The `ZXING_ENABLE_*` defines for [selected].
  static Map<String, String> definesFor(List<String> selected) => {
    for (final key in const [
      'qrcode',
      '1d',
      'aztec',
      'datamatrix',
      'maxicode',
      'pdf417',
    ])
      'ZXING_ENABLE_${key.toUpperCase()}': selected.contains(key) ? '1' : '0',
  };
}
