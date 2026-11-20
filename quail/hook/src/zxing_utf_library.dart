import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

import 'platform_flags.dart';

/// Builds zxing-cpp's `Utf.cpp` on its own, with its `EscapeNonGraphical`
/// renamed out of the way (ADR 0011): the original formats with
/// `std::wostringstream`, which links libc++'s locale code, about 150 KB.
/// quail's [replacement] gives the same output without streams; the
/// vendored source stays unmodified.
final class ZxingUtfLibrary {
  /// Creates the builder.
  const factory() = ZxingUtfLibrary._;

  const new _();

  /// The library name passed to the linker.
  static const String name = 'quail_zxing_utf';

  /// The vendored source, relative to the package root.
  static const String source = 'third_party/zxing-cpp/src/Utf.cpp';

  /// quail's stream-free `EscapeNonGraphical`, compiled with the reader.
  static const String replacement =
      'third_party/zxing-cpp/quail/escape_non_graphical.cpp';

  /// Compiles [source] into a static library in the output directory.
  Future<void> run(
    BuildInput input,
    BuildOutputBuilder output,
    Map<String, String?> defines,
  ) async {
    final os = input.config.code.targetOS;
    await CBuilder.library(
      name: name,
      sources: const [source],
      forcedIncludes: const ['third_party/zxing-cpp/quail/compat.h'],
      includes: const [
        'third_party/zxing-cpp/quail',
        'third_party/zxing-cpp/src',
      ],
      defines: {
        ...defines,
        'EscapeNonGraphical': 'QuailUnusedEscapeNonGraphical',
      },
      flags: PlatformFlags(os: os, root: input.packageRoot).compile(cpp: true),
      std: 'c++20',
      language: Language.cpp,
      linkModePreference: LinkModePreference.static,
    ).run(input: input, output: output);
  }
}
