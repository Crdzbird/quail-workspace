/// What combining scanned shares found (ADR 0084).
enum QrShareStatus {
  /// Enough shares agreed and the payload was restored.
  restored,

  /// Fewer distinct shares than the threshold: nothing can be learned.
  tooFew,

  /// Shares of different splits were mixed.
  mixed,

  /// A share's checksum does not match: it was misread or changed.
  damaged,

  /// Starts like a share but is cut short, badly encoded, inconsistent or
  /// of an unknown version.
  malformed,

  /// Every set of shares restored a payload whose tag does not match: a
  /// share was forged with a valid checksum.
  tampered,

  /// Not a share.
  notShare,
}
