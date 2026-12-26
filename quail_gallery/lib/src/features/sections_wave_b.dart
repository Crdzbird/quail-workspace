import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/compressed_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/handshake_demo.dart';
import 'package:quail_gallery/src/features/sealed_demo.dart';

/// Sections of the second wave features built together: 35, 36 and 42.
List<Widget> waveBSections() => [
  featureSection(
    35,
    'Compressed payloads',
    'compressPayload packs text, JSON, contacts and Wi-Fi codes with '
        'built-in dictionaries behind a fallback link, so other scanners '
        'still open a page; quail reads the data back directly.',
    compressedDemo(),
  ),
  featureSection(
    36,
    'Sealed codes',
    'QrSealer encrypts a payload to the X25519 key of one recipient with '
        'HKDF and ChaCha20-Poly1305, so only that QrRecipient can open it; '
        'any change is caught.',
    sealedDemo(),
  ),
  featureSection(
    42,
    'Phone handshake',
    'QrHandshake lets two phones exchange keys or contacts offline: each '
        'shows an offer, an answer and a confirm code and scans the '
        'other, both screens show six digits to compare, and the payloads '
        'travel encrypted.',
    const HandshakeDemo(),
  ),
];
