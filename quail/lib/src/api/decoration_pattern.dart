/// What fills an outline around the code (ADR 0026).
enum DecorationPattern {
  /// Seeded modules in the data's style.
  modules,

  /// Seeded dashes along rings one module apart around the code, kept one
  /// module clear of it and clipped to the outline.
  rings,
}
