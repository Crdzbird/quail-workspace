import 'package:hooks/hooks.dart';

/// Native build options read from `hooks: user_defines: quail:` in the
/// application's `pubspec.yaml`.
final class BuildOptions {
  /// Creates options with explicit values.
  const factory({required bool reader, required List<String> formats}) =
      BuildOptions._;

  const new _({required this.reader, required this.formats});

  /// Parses `reader` (bool, default true) and `formats` (list of zxing-cpp
  /// format keys, default `[qrcode]`; `qrcode` is always included).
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
    return BuildOptions._(reader: reader, formats: selected);
  }

  /// Whether the zxing-cpp reader is compiled in.
  final bool reader;

  /// The zxing-cpp format keys compiled in, sorted.
  final List<String> formats;
}
