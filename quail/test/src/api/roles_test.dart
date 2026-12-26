import 'package:quail/internal.dart';
import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  test('module roles describe every module of a version', () {
    final roles = moduleRoles(7);
    expect(roles.size, 45);
    expect(roles.roleAt(3, 3), ModuleRole.finderBall);
    expect(roles.roleAt(0, 0), ModuleRole.finderFrame);
    expect(roles.groupAt(roles.size - 1, 0), 1);
    expect(roles.roleAt(8, roles.size - 8), ModuleRole.darkModule);
    expect(roles.roleAt(roles.size - 11, 0), ModuleRole.version);
    final last = roles.size - 1;
    expect(roles.roleAt(last, last), ModuleRole.data);
    expect(roles.codewordAt(last, last), 0);
    expect(roles.bitAt(last, last), 7);
    expect(roles.codewordAt(0, 0), -1);
    expect(
      () => moduleRoles(41),
      throwsA(isA<QuailException>().having((e) => e.status, 'status', 1)),
    );
  });
}
