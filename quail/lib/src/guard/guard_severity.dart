/// How serious a guard finding is. All findings are advisory (ADR 0012).
enum GuardSeverity {
  /// Worth showing.
  info,

  /// Ask the user before acting.
  warning,

  /// Do not act without a clear, explicit user decision.
  danger,
}
