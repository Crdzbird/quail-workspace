import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/random/random_page.dart';
import 'package:quail_gallery/src/recipes/recipes_page.dart';
import 'package:quail_gallery/src/scanner/scanner_page.dart';
import 'package:quail_gallery/src/showcase/showcase.dart';
import 'package:quail_gallery/src/spike/spike_page.dart';

/// Tabs for recipes, random looks, the shape matrix, fills, outlines,
/// logos, motion, the scanner and the M0 spike.
final class GalleryHome extends StatelessWidget {
  /// Creates the home screen.
  const factory({Key? key}) = GalleryHome._;

  const new _({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 9,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('quail gallery'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Recipes'),
              Tab(text: 'Random'),
              Tab(text: 'Shapes'),
              Tab(text: 'Fills'),
              Tab(text: 'Outlines'),
              Tab(text: 'Logo'),
              Tab(text: 'Motion'),
              Tab(text: 'Scanner'),
              Tab(text: 'Spike'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            recipesPage(),
            randomPage(),
            shapesPage(),
            fillsPage(),
            outlinesPage(),
            logoPage(),
            motionPage(),
            scannerPage(),
            const SpikePage(),
          ],
        ),
      ),
    );
  }
}
