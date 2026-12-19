import 'package:hooks/hooks.dart';

/// Native build options read from `hooks: user_defines: quail:` in the
/// application's `pubspec.yaml`.
final class BuildOptions {
  /// Creates options with explicit values.
  const factory({
    required bool reader,
    required List<String> formats,
    bool cjkCharsets,
  }) = BuildOptions._;

  const new _({
    required this.reader,
    required this.formats,
    this.cjkCharsets = false,
  });

  /// Parses `reader` (bool, default true), `formats` (list of zxing-cpp
  /// format keys, default `[qrcode]`; `qrcode` is always included) and
  /// `cjk_charsets` (bool, default false).
  factory fromInput(HookInput input) {
    final reader = input.userDefines['reader'] ?? true;
    if (reader is! bool) {
      throw const FormatException('quail user define "reader" must be bool.');
    }
    final formats = input.userDefines['formats'] ?? const <Object?>[];
    if (formats is! List<Object?> || formats.any((f) => f is! String)) {
      throw const FormatException(
        'quail user define "formats" must be a list of strings.',
      );
    }
    final selected = {'qrcode', ...formats.cast<String>()}.toList()..sort();
    final cjk = input.userDefines['cjk_charsets'] ?? false;
    if (cjk is! bool) {
      throw const FormatException(
        'quail user define "cjk_charsets" must be bool.',
      );
    }
    return BuildOptions._(reader: reader, formats: selected, cjkCharsets: cjk);
  }

  /// Whether the zxing-cpp reader is compiled in. Without it the library is
  /// built for size: an app that leaves the reader out wants it small.
  final bool reader;

  /// The zxing-cpp format keys compiled in, sorted.
  final List<String> formats;

  /// Whether the Chinese and Korean multi-byte character sets (ECIs 28 to
  /// 32, about 100 KB of tables) are compiled in; off by default.
  final bool cjkCharsets;
}
