import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/backup_demo_state.dart';

/// A small file as pages of codes with a parity page per group, restored
/// on request from rendered codes with one whole page lost.
final class BackupDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = BackupDemo._;

  const new _({super.key});

  @override
  State<BackupDemo> createState() => BackupDemoState();
}
