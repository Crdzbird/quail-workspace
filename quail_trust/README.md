# quail_trust

Signed QR codes for [quail](https://pub.dev/packages/quail). Anyone can
print a QR code over yours. A signed code proves who made it: the scanner
checks an Ed25519 signature against the public keys your app trusts.

```dart
final signer = await QrSigner.fromSeed(secretSeed);
final payload = await signer.sign('https://example.com/menu');
```

The signature rides along without breaking the code: a web link gets it
as a `#qs1.` fragment, which browsers never send to the server, and other
text gets it on a last line. Ordinary scanners still open the link.

```dart
final trust = QrTrust({'Example Cafe': cafePublicKey});
final result = await trust.verify(scanned);
switch (result.status) {
  case QrTrustStatus.verified:
    print('Made by ${result.signer}: ${result.payload}');
  case QrTrustStatus.forged:
    print('Changed or faked: do not open');
  case QrTrustStatus.unknownSigner:
  case QrTrustStatus.unsigned:
    print('Maker unknown');
}
```

## What it proves, and what not

- A verified code was signed by the holder of that key and not changed
  since. Keep the seed secret, as you would a password.
- A copy of a signed code is still valid: signatures stop fakes, not
  photocopies. `QrRotatingCode` makes codes that expire every few
  seconds, so screenshots go stale.
- Structured payloads such as Wi-Fi or vCard text are not meant to carry a
  signature line.

The design is in
[ADR 0054](https://github.com/Crdzbird/quail-workspace/blob/main/adr/0054-signed-codes.md).

## License

Apache 2.0.
