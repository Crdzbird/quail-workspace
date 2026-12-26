import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

void main() {
  setUpAll(useCore);

  test('every payload that fits reads back', () {
    var checked = 0;
    final versions = <int>{};
    for (final alphabet in ['0123456789', r'ABCXYZ019 $%*+-./:', 'quail!?&']) {
      for (var n = 1; n <= 35; n++) {
        final text = List.generate(
          n,
          (i) => alphabet[(i * 7) % alphabet.length],
        ).join();
        for (final ecc in [
          null,
          EccLevel.low,
          EccLevel.medium,
          EccLevel.quartile,
        ]) {
          final QrMicroCode code;
          try {
            code = encodeMicro(text, ecc: ecc);
          } on EncodeException {
            continue;
          }
          final r = code.rasterize(4);
          final read = decodeFrame(
            FrameView(pixels: r.gray, width: r.side, height: r.side),
            pipeline: QrReadPipeline.stillImage.withFormats({
              QrFormat.microQrCode,
            }),
          ).results.firstOrNull?.text;
          expect(
            read,
            text,
            reason: 'M${code.version} ${code.ecc.name} "$text"',
          );
          versions.add(code.version * 10 + code.ecc.index);
          checked++;
        }
      }
    }
    expect(checked, greaterThan(150));
    expect(versions, hasLength(8));
  });
}
