import 'package:quail_flutter/src/fingerprint/fingerprint_hash.dart';
import 'package:quail_flutter/src/fingerprint/fingerprint_look.dart';
import 'package:quail_flutter/src/fingerprint/quail_fingerprint.dart';

/// The fingerprint look of [data] (ADR 0066): colours, module shape, eyes
/// and gradient drawn from the low 12 bits of `fingerprintHash`, so the
/// same payload and [salt] always look the same and a payload with even
/// one character changed almost always looks different, letting people
/// notice a swapped code. An app may pass its own [salt] so its looks
/// differ from other apps'. There are 4096 looks: a forger can find a
/// payload with the same look in a few thousand tries, so this is a hint
/// for people, not security; use signed codes (ADR 0054) for that.
QuailFingerprint fingerprintArt(String data, {String salt = ''}) {
  final hash = fingerprintHash(data, salt: salt);
  return fingerprintLook(data, hash, hash & 0xFFF);
}
