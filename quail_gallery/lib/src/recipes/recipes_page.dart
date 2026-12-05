import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/recipes/bars_on_gradient.dart';
import 'package:quail_gallery/src/recipes/gold_dots.dart';
import 'package:quail_gallery/src/recipes/purple_chain.dart';
import 'package:quail_gallery/src/recipes/round_badge.dart';
import 'package:quail_gallery/src/recipes/spiroglyph.dart';
import 'package:quail_gallery/src/showcase/code_check.dart';

/// The recipes of `docs/recipes.md`, with the data each one encodes.
List<(String, QuailCode)> recipes() => [
  ('Purple chain', purpleChain('https://example.com/chain')),
  (
    'Bars on a gradient with a logo',
    barsOnGradient(
      'https://example.com/bars',
      const AssetImage('assets/logo.png'),
    ),
  ),
  ('Gold dots at night', goldDots('https://example.com/dots')),
  (
    'Round badge with a logo',
    roundBadge(
      'https://example.com/badge',
      const AssetImage('assets/logo.png'),
    ),
  ),
  ('Spiroglyph', spiroglyph('https://example.com/spiral')),
];

/// Ready-made looks, each built from one function in `lib/src/recipes`.
Widget recipesPage() => SingleChildScrollView(
  padding: const EdgeInsets.all(16),
  child: Wrap(
    spacing: 24,
    runSpacing: 24,
    children: [
      for (final (name, code) in recipes())
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 240, height: 240, child: code),
            const SizedBox(height: 6),
            Text(name, style: const TextStyle(fontSize: 13)),
            CodeCheck(code: code, size: 240),
          ],
        ),
    ],
  ),
);
