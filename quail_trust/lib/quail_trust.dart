/// Signed and rotating QR codes for quail: `QrSigner` appends an Ed25519
/// signature and `QrTrust` tells who made a scanned code or flags a
/// forgery (ADR 0054); `QrRotatingCode` makes codes that expire every few
/// seconds (ADR 0055); `QrSealer` seals a payload so only one
/// `QrRecipient` can open it (ADR 0069); `QrHandshake` lets two phones
/// exchange payloads offline by scanning each other's codes (ADR 0075).
library;

export 'src/qr_handshake.dart' show QrHandshake;
export 'src/qr_handshake_failure.dart' show QrHandshakeFailure;
export 'src/qr_handshake_step.dart' show QrHandshakeStep;
export 'src/qr_recipient.dart' show QrRecipient;
export 'src/qr_rotating_code.dart' show QrRotatingCode;
export 'src/qr_rotation_result.dart' show QrRotationResult;
export 'src/qr_rotation_status.dart' show QrRotationStatus;
export 'src/qr_seal_result.dart' show QrSealResult;
export 'src/qr_seal_status.dart' show QrSealStatus;
export 'src/qr_sealer.dart' show QrSealer;
export 'src/qr_signer.dart' show QrSigner;
export 'src/qr_trust.dart' show QrTrust;
export 'src/qr_trust_result.dart' show QrTrustResult;
export 'src/qr_trust_status.dart' show QrTrustStatus;
