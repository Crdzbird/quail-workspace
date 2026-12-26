# quail_trust

Trust for [quail](https://pub.dev/packages/quail) QR codes: signed,
rotating, sealed and shared-secret codes, a phone-to-phone handshake, and
copy detection.

Anyone can print a QR code over yours. A signed code proves who made it: the scanner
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

## Sealed codes

`QrSealer` encrypts a payload to one recipient's X25519 key, so only that
recipient's app can read the code; other scanners see text that means
nothing.

```dart
final ana = await QrRecipient.generate();
final sealed = await QrSealer(ana.publicKey).seal('WIFI:S:Home;P:secret;;');
final result = await ana.open(sealed);
print('${result.status}: ${result.payload}');
```

A sealed code does not say who sealed it: anyone with the public key can
seal to it. Sign it as well when that matters
([ADR 0069](https://github.com/Crdzbird/quail-workspace/blob/main/adr/0069-sealed-codes.md)).

## Phone handshake

`QrHandshake` lets two phones swap payloads, such as contacts, offline by
scanning each other's codes: offer, answer and confirm. Both screens then
show the same six digits; the people compare them before trusting the
exchange, which is the only guard against a man in the middle
([ADR 0075](https://github.com/Crdzbird/quail-workspace/blob/main/adr/0075-phone-handshake.md)).

## Shared secrets

`shareSecret` splits a payload into `count` codes by Shamir secret
sharing; any `threshold` of them restore it with `combineShares`, and fewer
reveal nothing.

```dart
final cards = shareSecret('vault code 4711', threshold: 3, count: 5);
final result = combineShares([cards[0], cards[2], cards[4]]);
print('${result.status}: ${result.payload}');
```

See [ADR 0084](https://github.com/Crdzbird/quail-workspace/blob/main/adr/0084-shared-secret-codes.md).

## Copy detection

`copyProtect` fills a code's centre with fine noise seeded from a secret,
and `checkCopy` scores a photo of the print to tell an original from a
photocopy. It is tuned on simulated prints, copiers and cameras only: test
it with your own printer and phones, and set the threshold from those
results, before relying on it
([ADR 0079](https://github.com/Crdzbird/quail-workspace/blob/main/adr/0079-copy-detection.md)).

## License

Apache 2.0.
