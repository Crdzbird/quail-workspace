/// Symbologies the reader can be asked for (ADR 0010). Only [qrCode] is
/// compiled by default; asking for a format the build lacks throws a
/// `QuailException`. Micro QR and rMQR are not read yet (ADR 0013).
enum QrFormat {
  /// QR Code, models 1 and 2.
  qrCode(1, 'QR Code'),

  /// Micro QR: not read yet, asking for it throws a `QuailException`.
  microQrCode(2, 'Micro QR Code'),

  /// Rectangular Micro QR: not read yet, asking for it throws a
  /// `QuailException`.
  rmqrCode(4, 'rMQR Code'),

  /// All linear barcodes (opt-in build define `1d`).
  linear(8, 'Linear'),

  /// Aztec (opt-in build define `aztec`).
  aztec(16, 'Aztec'),

  /// Data Matrix (opt-in build define `datamatrix`).
  dataMatrix(32, 'Data Matrix'),

  /// MaxiCode (opt-in build define `maxicode`).
  maxiCode(64, 'MaxiCode'),

  /// PDF417 (opt-in build define `pdf417`).
  pdf417(128, 'PDF417');

  new(this.bit, this.label);

  /// The format's bit in the C ABI.
  final int bit;

  /// A readable name.
  final String label;
}
