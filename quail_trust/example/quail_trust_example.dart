import 'dart:io';

import 'package:quail_trust/quail_trust.dart';

/// Signs a link, then verifies it and a changed copy.
Future<void> main() async {
  final signer = await QrSigner.generate();
  final signed = await signer.sign('https://example.com/menu');
  final trust = QrTrust({'Example Cafe': signer.publicKey});
  final ok = await trust.verify(signed);
  final changed = await trust.verify(signed.replaceFirst('menu', 'pay'));
  stdout.writeln('$signed\n${ok.status} by ${ok.signer}\n${changed.status}');
}
