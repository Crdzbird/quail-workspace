import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_wave_a.dart';
import 'package:quail_gallery/src/features/sections_wave_b.dart';
import 'package:quail_gallery/src/features/sections_wave_c.dart';
import 'package:quail_gallery/src/features/sections_wave_d.dart';
import 'package:quail_gallery/src/features/sections_wave_e.dart';

/// Sections of the second wave of the roadmap, 32 to 46, in number order.
List<Widget> waveSections() {
  final data = waveBSections();
  final physical = waveCSections();
  return [
    ...waveASections(),
    ...data.take(2),
    ...physical.take(2),
    ...waveDSections(),
    data[2],
    ...waveESections(),
    physical[2],
  ];
}
