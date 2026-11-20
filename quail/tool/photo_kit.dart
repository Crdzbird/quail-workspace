import 'dart:convert';
import 'dart:io';

import 'package:quail/quail.dart';

import 'src/photo_kit_codes.dart';

/// Writes the photo capture kit (ADR 0018):
/// `dart run tool/photo_kit.dart test/photo_corpus/kit`.
void main(List<String> args) {
  final dir = args.single;
  final cards = StringBuffer();
  final manifest = <Map<String, Object>>[];
  for (final (id, label, ecc, style, fg, bg) in kitCodes) {
    final code = QrEncoder(options: EncodeOptions(ecc: ecc, boostEcc: false))
        .encode(kitPayload(id));
    final logo = id == 'P06'
        ? solveLogo(code, const QrLogo(width: 8, height: 8))
        : null;
    final svg = QrRenderer(style: style)
        .geometry(code, hidden: logo?.hidden)
        .toSvg(
          QrExportOptions(
            foreground: QrColor(fg),
            background: QrColor(bg),
            title: id,
          ),
        );
    final mark = logo == null ? '' : '<div class="logo">LOGO</div>';
    cards.writeln(
      '<figure><div class="code">$svg$mark</div><figcaption>$id: $label</figcaption></figure>',
    );
    manifest.add({
      'id': id,
      'label': label,
      'payload': kitPayload(id),
      'version': code.version,
      'ecc': code.ecc.name,
    });
  }
  File('$dir/index.html').writeAsStringSync(_page(cards.toString()));
  File('$dir/codes.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(manifest));
}

String _page(String cards) =>
    '''

<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>quail photo kit</title>
<style>
body{font-family:sans-serif;margin:16px;background:#fff}
main{display:grid;grid-template-columns:repeat(2,1fr);gap:24px}
figure{margin:0;text-align:center}
.code{position:relative;width:6.5cm;margin:auto}
.code svg{width:100%;height:auto;display:block}
.logo{position:absolute;left:50%;top:50%;width:17.7%;height:17.7%;transform:translate(-50%,-50%);background:#E65100;color:#fff;border-radius:12%;display:flex;align-items:center;justify-content:center;font-weight:bold;font-size:10pt}
figcaption{font-size:11pt;margin-top:6px}
@media print{main{gap:12px}}
</style></head><body><main>
$cards</main></body></html>
''';
