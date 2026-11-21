/// Where the code sits inside its outline (ADR 0025).
enum SilhouettePlacement {
  /// In the centre of the outline's square.
  centre,

  /// In the largest square the outline holds, wherever it is, so any
  /// figure (an animal, a person, a map) can carry a code.
  widest,
}
