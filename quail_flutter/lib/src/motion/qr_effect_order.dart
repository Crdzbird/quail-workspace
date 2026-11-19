/// The order in which modules move during a transition.
enum QrEffectOrder {
  /// All modules at once.
  together,

  /// Row by row, left to right, like a typewriter.
  reading,

  /// Outward from the effect's focus, like a ripple.
  radial,

  /// Along the effect's direction, like a wave.
  linear,

  /// In a fixed pseudo-random order.
  random,
}
