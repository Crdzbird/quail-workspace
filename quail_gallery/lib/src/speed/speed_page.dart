import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/speed/speed_page_state.dart';

/// Times the core on this device, off the UI isolate.
final class SpeedPage extends StatefulWidget {
  /// Creates the page; each task runs for about [budget].
  const factory({Key? key, Duration budget}) = SpeedPage._;

  const new _({super.key, this.budget = const Duration(milliseconds: 200)});

  /// Time per task.
  final Duration budget;

  @override
  State<SpeedPage> createState() => SpeedPageState();
}
