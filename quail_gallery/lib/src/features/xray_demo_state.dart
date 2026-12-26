import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/xray_demo.dart';

/// State of [XrayDemo].
final class XrayDemoState extends State<XrayDemo> {
  final QrCode _code = const QrEncoder(
    options: EncodeOptions(
      ecc: EccLevel.quartile,
      minVersion: 7,
      boostEcc: false,
    ),
  ).encode('https://pub.dev/packages/quail');
  bool _order = true;
  bool _mask = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 8,
        children: [
          FilterChip(
            label: const Text('codeword order'),
            selected: _order,
            onSelected: (v) => setState(() => _order = v),
          ),
          FilterChip(
            label: const Text('mask'),
            selected: _mask,
            onSelected: (v) => setState(() => _mask = v),
          ),
        ],
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: 360,
        child: QuailXray(code: _code, showOrder: _order, showMask: _mask),
      ),
    ],
  );
}
