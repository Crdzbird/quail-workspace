import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

import 'src/quail_native_build.dart';

Future<void> main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) {
      return;
    }
    await QuailNativeBuild(input: input).run(output);
  });
}
