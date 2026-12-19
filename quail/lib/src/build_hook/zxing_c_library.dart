import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';
import 'package:quail/src/build_hook/platform_flags.dart';

/// Builds the C sources of zxing-cpp (`.c` files) as a static C library.
///
/// `native_toolchain_c` compiles every source of one builder in one language.
/// C files compiled as C++ break where `char` is unsigned (ARM Android), so
/// they get their own C build that the C++ library links.
final class ZxingCLibrary {
  /// Creates the builder for [sources], paths relative to the package root.
  const factory({
    required List<String> sources,
    List<String> includes,
    Map<String, String?> defines,
  }) = ZxingCLibrary._;

  const new _({
    required this.sources,
    this.includes = const [],
    this.defines = const {},
  });

  /// The C sources among [zxingSources], with libzueci replaced by quail's
  /// generated copy (`tool/zueci_quail.py`), whose Chinese and Korean
  /// tables can be left out.
  static List<String> sourcesOf(List<String> zxingSources) =>
      zxingSources.where((s) => s.endsWith('.c')).map(_local).toList();

  static String _local(String source) =>
      source.endsWith('libzueci/zueci.c') ? 'src/zueci/zueci_quail.c' : source;

  /// The library name passed to the linker.
  static const String name = 'quail_zxing_c';

  /// The C sources.
  final List<String> sources;

  /// Include directories.
  final List<String> includes;

  /// Preprocessor defines.
  final Map<String, String?> defines;

  /// Compiles [sources] into a static library in the output directory.
  Future<void> run(BuildInput input, BuildOutputBuilder output) async {
    final os = input.config.code.targetOS;
    await CBuilder.library(
      name: name,
      sources: sources,
      includes: includes,
      defines: defines,
      flags: PlatformFlags(os: os, root: input.packageRoot).compile(cpp: false),
      linkModePreference: LinkModePreference.static,
    ).run(input: input, output: output);
  }
}
