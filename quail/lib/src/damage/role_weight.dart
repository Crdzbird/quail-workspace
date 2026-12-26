import 'package:quail/src/api/module_role.dart';

/// How much losing a function module of [role] hurts, 0 to 1: finders are
/// how scanners find the code; format and version have two copies.
double roleWeight(ModuleRole role) => switch (role) {
  ModuleRole.finderFrame || ModuleRole.finderBall || ModuleRole.separator => 1,
  ModuleRole.timing ||
  ModuleRole.alignmentFrame ||
  ModuleRole.alignmentBall => 0.7,
  ModuleRole.format => 0.6,
  ModuleRole.version => 0.5,
  ModuleRole.darkModule => 0.3,
  ModuleRole.data => 0,
};
