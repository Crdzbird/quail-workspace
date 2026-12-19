import 'package:code_assets/code_assets.dart';

/// Compiler and linker flags per target, for hardening and size.
final class PlatformFlags {
  /// Creates the flags for [os]; [root] is the package root.
  const factory({required OS os, required Uri root}) = PlatformFlags._;

  const new _({required this.os, required this.root});

  /// The target operating system.
  final OS os;

  /// The package root, used to locate the export lists in `src/c_api/`.
  final Uri root;

  /// Compile flags for C++ ([cpp] true) or C sources.
  List<String> compile({required bool cpp}) {
    if (os == OS.windows) {
      return [if (cpp) '/EHsc', if (cpp) '/GR-', '/GS', '/Gy', '/utf-8'];
    }
    return [
      '-fvisibility=hidden',
      if (cpp) '-fvisibility-inlines-hidden',
      if (cpp) '-fno-rtti',
      '-fstack-protector-strong',
      '-ffunction-sections',
      '-fdata-sections',
      if (os == OS.android) '-faddrsig',
      '-Wall',
      '-Wextra',
      '-Wno-missing-braces',
    ];
  }

  /// Linker flags for the final shared library.
  List<String> get link => [
    ...?_linker[os.name],
    if (os == OS.android || os == OS.linux)
      '-Wl,--version-script=${_path('exports.map')}',
    if (os == OS.iOS || os == OS.macOS)
      '-Wl,-exported_symbols_list,${_path('exports.txt')}',
  ];

  String _path(String name) => root.resolve('src/c_api/$name').toFilePath();

  static const Map<String, List<String>> _linker = {
    'android': [
      '-Wl,--defsym=__cxa_demangle=quail_no_demangle',
      '-Wl,--exclude-libs,ALL',
      '-Wl,--gc-sections',
      '-Wl,--icf=safe',
      '-Wl,-z,relro',
      '-Wl,-z,now',
    ],
    'linux': [
      '-Wl,--exclude-libs,ALL',
      '-Wl,--gc-sections',
      '-Wl,-z,relro',
      '-Wl,-z,now',
    ],
    'ios': ['-Wl,-dead_strip'],
    'macos': ['-Wl,-dead_strip'],
  };
}
