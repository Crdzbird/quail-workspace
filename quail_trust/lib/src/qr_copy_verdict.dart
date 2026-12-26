/// What `checkCopy` concluded about a photographed print (ADR 0079).
enum QrCopyVerdict {
  /// The patch matches well: an original print, as far as the simulation
  /// behind the threshold can tell.
  original,

  /// The code reads but its patch is missing or matches poorly: likely a
  /// copy, or a photo too poor to judge.
  copy,

  /// The code did not read.
  unreadable,
}
