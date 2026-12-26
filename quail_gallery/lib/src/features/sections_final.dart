import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_wave_f.dart';
import 'package:quail_gallery/src/features/sections_wave_g.dart';
import 'package:quail_gallery/src/features/sections_wave_h.dart';
import 'package:quail_gallery/src/features/sections_wave_i.dart';

/// Sections of the final round of the roadmap, 47 to 58, in number order.
List<Widget> finalSections() {
  final craft = waveFSections();
  final data = waveGSections();
  final insight = waveHSections();
  return [
    ...craft.take(2),
    data[0],
    insight[0],
    ...waveISections(),
    ...insight.skip(1),
    data[1],
    craft[2],
  ];
}
