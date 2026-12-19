import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

import 'build_options.dart';
import 'platform_flags.dart';
import 'quail_sources.dart';
import 'zxing_c_library.dart';
import 'zxing_manifest.dart';
import 'zxing_utf_library.dart';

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
    if (options.reader) {
      await const ZxingUtfLibrary().run(input, output, defines);
    }
    final flags = PlatformFlags(os: os, root: input.packageRoot);
    final builder = CBuilder.library(
      name: 'quail',
      assetName: 'src/native/quail_native.dart',
      sources: uniqueNames([
        ...coreSources(input.packageRoot),
        if (options.reader) ...sourcesIn(input.packageRoot, 'reader'),
        ...zxingSources.where(
          (s) => !s.endsWith('.c') && s != ZxingUtfLibrary.source,
        ),
        if (options.reader) ZxingUtfLibrary.replacement,
      ]),
      forcedIncludes: [if (options.reader) '${_zxing}quail/compat.h'],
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
        if (options.reader) ZxingUtfLibrary.name,
        if (os == OS.android || os == OS.linux) 'm',
      ],
      frameworks: const [],
      std: 'c++20',
      language: Language.cpp,
      cppLinkStdLib: os == OS.android ? 'c++_static' : null,
    );
    await builder.run(input: input, output: output);
  }
}
