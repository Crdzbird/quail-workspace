import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/rotating/quail_rotating_code_state.dart';

/// A code whose payload changes every [period] (ADR 0055), such as a
/// ticket from `QrRotatingCode.payloadAt` in quail_trust. It asks
/// [payloadAt] for each new window on time and draws it with [builder],
/// which by default morphs between payloads.
final class QuailRotatingCode extends StatefulWidget {
  /// Creates the code.
  const factory({
    required Future<String> Function(DateTime now) payloadAt,
    required Duration period,
    Widget Function(String data)? builder,
    DateTime Function() clock,
    Key? key,
  }) = QuailRotatingCode._;

  const new _({
    required this.payloadAt,
    required this.period,
    this.builder,
    this.clock = DateTime.now,
    super.key,
  });

  /// The payload for the window of a time.
  final Future<String> Function(DateTime now) payloadAt;

  /// How long each payload lasts; windows start at multiples of it.
  final Duration period;

  /// Draws a payload; null draws a morphing `QuailCode`.
  final Widget Function(String data)? builder;

  /// The current time.
  final DateTime Function() clock;

  @override
  State<QuailRotatingCode> createState() => QuailRotatingCodeState();
}
