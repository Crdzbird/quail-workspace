import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

import 'platform_flags.dart';

/// Builds the C sources of zxing-cpp (`.c` files) as a static C library.
///
/// `native_toolchain_c` compiles every source of one builder in one language.
/// C files compiled as C++ break where `char` is unsigned (ARM Android), so
/// they get their own C build that the C++ library links.
final class ZxingCLibrary {
  /// Creates the builder for [sources], paths relative to the package root.
  const factory({required List<String> sources}) = ZxingCLibrary._;

  const new _({required this.sources});

  /// The library name passed to the linker.
  static const String name = 'quail_zxing_c';

  /// The C sources.
  final List<String> sources;

  /// Compiles [sources] into a static library in the output directory.
  Future<void> run(BuildInput input, BuildOutputBuilder output) async {
    final os = input.config.code.targetOS;
    await CBuilder.library(
      name: name,
      sources: sources,
      flags: PlatformFlags(os: os, root: input.packageRoot).compile(cpp: false),
      linkModePreference: LinkModePreference.static,
    ).run(input: input, output: output);
  }
}
