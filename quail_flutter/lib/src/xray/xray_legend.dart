import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/xray/xray_colors.dart';

Widget _entry(Color color, String text) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox.square(dimension: 12, child: ColoredBox(color: color)),
    const SizedBox(width: 4),
    Text(text),
  ],
);

String _name(QrXrayPart part) => switch (part) {
  QrXrayPart.errorCorrection => 'error correction',
  QrXrayPart.darkModule => 'dark module',
  _ => part.name,
};

/// The legend of an X-ray: each part present with its colour and module
/// count, and the codeword totals.
Widget xrayLegend(QrXray xray) => Wrap(
  spacing: 12,
  runSpacing: 4,
  children: [
    for (final part in QrXrayPart.values)
      if (xray.count(part) > 0)
        _entry(
          part == QrXrayPart.data || part == QrXrayPart.errorCorrection
              ? codewordColor(
                  0,
                  xray.blockCount,
                  ecc: part == QrXrayPart.errorCorrection,
                )
              : xrayColor(part),
          '${_name(part)} ${xray.count(part)}',
        ),
    Text(
      '${xray.dataCodewords} data and ${xray.eccCodewords} error correction '
      'codewords in ${xray.blockCount} blocks, a hue per block; mask '
      '${xray.code.mask}',
    ),
  ],
);
