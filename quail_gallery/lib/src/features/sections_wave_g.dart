import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/backup_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/sound_demo.dart';

/// Sections of the final round's paper backup and sound twin, 49 and 57.
List<Widget> waveGSections() => [
  featureSection(
    49,
    'Paper backup',
    'QrPaperBackup prints a file across pages of dense codes with a '
        'Reed-Solomon parity page after each group of pages; every code '
        'carries the backup id, its page and slot, the layout and a '
        'CRC-32, and QrBackupRestorer rebuilds the file from codes read '
        'in any order, even with a whole page lost.',
    const BackupDemo(),
  ),
  featureSection(
    57,
    'Sound twin',
    'QrSoundTwin turns a payload into a short sound, pure Dart: a pilot '
        'tone, then 20 ms symbols of two tones from banks that alternate '
        'between 1.5 and 7.8 kHz, with Reed-Solomon and a CRC-16, written '
        'as a WAV file that any player can play. readSoundTwin finds the '
        'pilot, undoes the playback speed and reads a recording.',
    const SoundDemo(),
  ),
];
