import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/handshake_demo_state.dart';

/// Two simulated phones that exchange contacts offline: each scan renders
/// the other phone's code and reads it with quail's reader.
final class HandshakeDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = HandshakeDemo._;

  const new _({super.key});

  @override
  State<HandshakeDemo> createState() => HandshakeDemoState();
}
