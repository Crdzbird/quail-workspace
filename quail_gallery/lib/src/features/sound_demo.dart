import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sound_demo_state.dart';

/// A payload as a short sound with its waveform, and on request a
/// simulated recording in a noisy, echoing room, decoded back.
final class SoundDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = SoundDemo._;

  const new _({super.key});

  @override
  State<SoundDemo> createState() => SoundDemoState();
}
