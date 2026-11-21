import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/random/random_page_state.dart';

/// Random looks (ADR 0027): re-roll, seed, safety, logo and a pin per
/// part, with the Dart call that makes the code shown.
final class RandomPage extends StatefulWidget {
  /// Creates the page.
  const factory({Key? key}) = RandomPage._;

  const new _({super.key});

  @override
  State<RandomPage> createState() => RandomPageState();
}

/// The random page.
Widget randomPage() => const RandomPage();
