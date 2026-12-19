import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';
import 'package:quail/src/build_hook/build_options.dart';
import 'package:quail/src/build_hook/platform_flags.dart';
import 'package:quail/src/build_hook/quail_sources.dart';
import 'package:quail/src/build_hook/zxing_c_library.dart';
import 'package:quail/src/build_hook/zxing_manifest.dart';

/// Builds the quail native library from the package sources.
final class QuailNativeBuild {
  /// Creates a build for [input].
  const factory({required BuildInput input}) = QuailNativeBuild._;

  const new _({required this.input});

  /// The hook input.
  final BuildInput input;

  static const _zxing = 'third_party/zxing-cpp/';

  /// Compiles the library and adds it to [output] as a code asset.
  Future<void> run(BuildOutputBuilder output) async {
    final options = BuildOptions.fromInput(input);
    final os = input.config.code.targetOS;
    final manifest = ZxingManifest.read(input.packageRoot.resolve(_zxing));
    final zxingSources = [
      if (options.reader)
        for (final source in manifest.sourcesFor(options.formats))
          '${_zxing}src/$source',
    ];
    final defines = {
      'QUAIL_WITH_READER': options.reader ? '1' : '0',
      if (options.reader) 'ZXING_INTERNAL': null,
      if (options.reader) ...ZxingManifest.definesFor(options.formats),
    };
    final cSources = ZxingCLibrary.sourcesOf(zxingSources);
    if (cSources.isNotEmpty) {
      await ZxingCLibrary(
        sources: cSources,
        includes: ['${_zxing}src/libzueci'],
        defines: {if (!options.cjkCharsets) 'QUAIL_ZUECI_NO_CJK': null},
      ).run(input, output);
    }
    final flags = PlatformFlags(os: os, root: input.packageRoot);
    final builder = CBuilder.library(
      name: 'quail',
      assetName: 'src/core/native/ffi_bindings_core.dart',
      sources: uniqueNames([
        ...coreSources(input.packageRoot),
        if (options.reader) ...sourcesIn(input.packageRoot, 'reader'),
        ...zxingSources.where((s) => !s.endsWith('.c')),
      ]),
      includes: [
        'src/c_api',
        'src',
        if (options.reader) '${_zxing}quail',
        if (options.reader) '${_zxing}src',
      ],
      defines: defines,
      flags: [...flags.compile(cpp: true), ...flags.link],
      libraries: [
        if (cSources.isNotEmpty) ZxingCLibrary.name,
        if (os == OS.android || os == OS.linux) 'm',
      ],
      frameworks: const [],
      std: 'c++20',
      language: Language.cpp,
      optimizationLevel: options.reader
          ? OptimizationLevel.o3
          : OptimizationLevel.oS,
      cppLinkStdLib: os == OS.android ? 'c++_static' : null,
    );
    await builder.run(input: input, output: output);
  }
}
