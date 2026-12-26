/// Signed QR codes for quail (ADR 0054): `QrSigner` appends an Ed25519
/// signature to a payload, and `QrTrust` tells who made a scanned code or
/// flags a forgery.
library;

export 'src/qr_signer.dart' show QrSigner;
export 'src/qr_trust.dart' show QrTrust;
export 'src/qr_trust_result.dart' show QrTrustResult;
export 'src/qr_trust_status.dart' show QrTrustStatus;
