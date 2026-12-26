import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_trust/quail_trust.dart';

/// One simulated phone of the handshake demo: its code, its step, the six
/// digits to compare and what it received.
Widget phonePanel(String name, QrHandshake? phone) => SizedBox(
  width: 220,
  child: Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SizedBox.square(
            dimension: 180,
            child: phone == null ? null : QuailCode(data: phone.code),
          ),
          Text('shows: ${phone?.step.name ?? '...'}'),
          Text(
            'digits: ${phone?.digits ?? '-'}',
            style: const TextStyle(fontSize: 20, fontFamily: 'monospace'),
          ),
          Text(
            'received: ${phone?.received ?? '-'}',
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    ),
  ),
);
