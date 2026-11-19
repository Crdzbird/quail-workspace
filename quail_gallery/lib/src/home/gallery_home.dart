import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/showcase/showcase.dart';
import 'package:quail_gallery/src/spike/spike_page.dart';

/// Tabs for the shape matrix, fills, logos, motion and the M0 spike.
final class GalleryHome extends StatelessWidget {
  /// Creates the home screen.
  const factory({Key? key}) = GalleryHome._;

  const new _({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('quail gallery'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Shapes'),
              Tab(text: 'Fills'),
              Tab(text: 'Logo'),
              Tab(text: 'Motion'),
              Tab(text: 'Spike'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            shapesPage(),
            fillsPage(),
            logoPage(),
            motionPage(),
            const SpikePage(),
          ],
        ),
      ),
    );
  }
}
