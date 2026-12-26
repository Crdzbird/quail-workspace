/// Signed and rotating QR codes for quail: `QrSigner` appends an Ed25519
/// signature and `QrTrust` tells who made a scanned code or flags a
/// forgery (ADR 0054); `QrRotatingCode` makes codes that expire every few
/// seconds (ADR 0055).
library;

export 'src/qr_rotating_code.dart' show QrRotatingCode;
export 'src/qr_rotation_result.dart' show QrRotationResult;
export 'src/qr_rotation_status.dart' show QrRotationStatus;
export 'src/qr_signer.dart' show QrSigner;
export 'src/qr_trust.dart' show QrTrust;
export 'src/qr_trust_result.dart' show QrTrustResult;
export 'src/qr_trust_status.dart' show QrTrustStatus;
