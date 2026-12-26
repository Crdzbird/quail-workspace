import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/eyes/eyes_page.dart';
import 'package:quail_gallery/src/features/features_page.dart';
import 'package:quail_gallery/src/fix/fix_page.dart';
import 'package:quail_gallery/src/lab/pattern_lab.dart';
import 'package:quail_gallery/src/patterns/pattern_mix_page.dart';
import 'package:quail_gallery/src/patterns/patterns_page.dart';
import 'package:quail_gallery/src/random/random_page.dart';
import 'package:quail_gallery/src/recipes/recipes_page.dart';
import 'package:quail_gallery/src/scanner/scanner_page.dart';
import 'package:quail_gallery/src/showcase/showcase.dart';
import 'package:quail_gallery/src/speed/speed_page.dart';

/// Tabs for the roadmap features, recipes, random looks, patterns and
/// their combinations, the pattern lab, eye shapes, the shape matrix,
/// fills, outlines, decoration, logos, fixes and print sizes, motion, the
/// scanner and a speed test.
final class GalleryHome extends StatelessWidget {
  /// Creates the home screen.
  const factory({Key? key}) = GalleryHome._;

  const new _({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 16,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('quail gallery'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Features'),
              Tab(text: 'Recipes'),
              Tab(text: 'Random'),
              Tab(text: 'Patterns'),
              Tab(text: 'Pattern mix'),
              Tab(text: 'Pattern lab'),
              Tab(text: 'Eyes'),
              Tab(text: 'Shapes'),
              Tab(text: 'Fills'),
              Tab(text: 'Outlines'),
              Tab(text: 'Decoration'),
              Tab(text: 'Logo'),
              Tab(text: 'Fix'),
              Tab(text: 'Motion'),
              Tab(text: 'Scanner'),
              Tab(text: 'Speed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            featuresPage(),
            recipesPage(),
            randomPage(),
            patternsPage(),
            patternMixPage(),
            const PatternLab(),
            eyesPage(),
            shapesPage(),
            fillsPage(),
            outlinesPage(),
            decorationPage(),
            logoPage(),
            fixPage(),
            motionPage(),
            scannerPage(),
            const SpeedPage(),
          ],
        ),
      ),
    );
  }
}
