@TestOn('vm')
@Timeout(Duration(minutes: 5))
library;

import 'dart:ffi';
import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:test/test.dart';

import '../../hook/build.dart' as build_hook;

typedef _HasReader = int Function();

PackageUserDefines _defines(Map<String, Object?> defines) {
  return PackageUserDefines(
    workspacePubspec: PackageUserDefinesSource(
      defines: defines,
      basePath: Uri.directory('.'),
    ),
  );
}

int _hasReader(BuildOutput output) {
  final built = File.fromUri(output.assets.code.single.file!);
  final copy = built.copySync(
    '${Directory.systemTemp.createTempSync('quail_hook_').path}'
    '${Platform.pathSeparator}${built.uri.pathSegments.last}',
  );
  final library = DynamicLibrary.open(copy.path);
  return library
      .lookupFunction<Int32 Function(), _HasReader>('qr_has_reader')
      .call();
}

void main() {
  group('build hook', () {
    test('builds the reader by default as the quail_native asset', () async {
      await testCodeBuildHook(
        mainMethod: build_hook.main,
        check: (input, output) {
          expect(
            output.assets.code.single.id,
            equals('package:quail/src/core/native/ffi_bindings_core.dart'),
          );
          expect(_hasReader(output), equals(1));
        },
      );
    });

    test('builds without the reader when reader is false', () async {
      await testCodeBuildHook(
        mainMethod: build_hook.main,
        userDefines: _defines({'reader': false}),
        check: (input, output) => expect(_hasReader(output), equals(0)),
      );
    });

    test('rejects an unknown format', () async {
      await expectLater(
        testCodeBuildHook(
          mainMethod: build_hook.main,
          userDefines: _defines({
            'formats': ['qrcode', 'nope'],
          }),
          check: (input, output) {},
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects a reader value that is not a bool', () async {
      await expectLater(
        testCodeBuildHook(
          mainMethod: build_hook.main,
          userDefines: _defines({'reader': 'yes'}),
          check: (input, output) {},
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
