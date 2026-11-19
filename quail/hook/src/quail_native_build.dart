import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

import 'build_options.dart';
import 'platform_flags.dart';
import 'zxing_c_library.dart';
import 'zxing_manifest.dart';

/// Builds the quail native library from the package sources.
final class QuailNativeBuild {
  /// Creates a build for [input].
  const factory({required BuildInput input}) = QuailNativeBuild._;

  const new _({required this.input});

  /// The hook input.
  final BuildInput input;

  static const _zxing = 'third_party/zxing-cpp/';

  static const _coreDirectories = [
    'c_api',
    'encoder',
    'roles',
    'geometry',
    'raster',
    'export',
    'solver',
  ];

  List<String> _coreSources() => [
    for (final folder in _coreDirectories) ..._sourcesIn(folder),
  ];

  List<String> _sourcesIn(String folder) {
    final dir = Directory.fromUri(input.packageRoot.resolve('src/$folder/'));
    final names = [
      for (final entity in dir.listSync())
        if (entity.path.endsWith('.cpp')) entity.uri.pathSegments.last,
    ]..sort();
    return [for (final name in names) 'src/$folder/$name'];
  }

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
    final cSources = zxingSources.where((s) => s.endsWith('.c')).toList();
    if (cSources.isNotEmpty) {
      await ZxingCLibrary(sources: cSources).run(input, output);
    }
    final flags = PlatformFlags(os: os, root: input.packageRoot);
    final builder = CBuilder.library(
      name: 'quail',
      assetName: 'src/native/quail_native.dart',
      sources: [
        ..._coreSources(),
        if (options.reader) ..._sourcesIn('reader'),
        ...zxingSources.where((s) => !s.endsWith('.c')),
      ],
      forcedIncludes: [if (options.reader) '${_zxing}quail/compat.h'],
      includes: [
        'src/c_api',
        'src',
        if (options.reader) '${_zxing}quail',
        if (options.reader) '${_zxing}src',
      ],
      defines: {
        'QUAIL_WITH_READER': options.reader ? '1' : '0',
        if (options.reader) 'ZXING_INTERNAL': null,
        if (options.reader) ...ZxingManifest.definesFor(options.formats),
      },
      flags: [...flags.compile(cpp: true), ...flags.link],
      libraries: [
        if (cSources.isNotEmpty) ZxingCLibrary.name,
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
