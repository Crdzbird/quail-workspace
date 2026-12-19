import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail/quail.dart';
import 'package:quail_gallery/src/speed/measure_speed.dart';
import 'package:quail_gallery/src/speed/speed_page.dart';
import 'package:quail_gallery/src/speed/speed_result.dart';

/// State of [SpeedPage]: the results of the last run.
final class SpeedPageState extends State<SpeedPage> {
  List<SpeedResult>? _results;

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    setState(() => _results = null);
    final results = await compute(measureSpeed, widget.budget);
    if (mounted) {
      setState(() => _results = results);
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    if (results == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final abi = quailAbiVersion();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Median time per call on this device, C ABI ${abi >> 16}.'
          '${abi & 0xffff}. Debug builds time the same native code with '
          'slower Dart around it.',
          style: const TextStyle(fontSize: 12),
        ),
        for (final r in results)
          ListTile(
            dense: true,
            title: Text(r.task),
            trailing: Text(speedLabel(r.micros), key: Key(r.task)),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(onPressed: _run, child: const Text('Run again')),
        ),
      ],
    );
  }
}
