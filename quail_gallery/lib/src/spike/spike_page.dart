import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/spike/spike_report.dart';
import 'package:quail_gallery/src/spike/spike_runner.dart';

/// Shows the result of the M0 native spike on this device.
final class SpikePage extends StatefulWidget {
  /// Creates the spike page.
  const factory({Key? key}) = SpikePage._;

  const new _({super.key});

  @override
  State<SpikePage> createState() => _SpikePageState();
}

final class _SpikePageState extends State<SpikePage> {
  late final Future<SpikeReport> _report = rootBundle
      .loadString('assets/spike_v1_m.txt')
      .then(runSpike);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('quail M0 spike')),
      body: Center(
        child: FutureBuilder<SpikeReport>(
          future: _report,
          builder: (context, snapshot) {
            final report = snapshot.data;
            if (snapshot.hasError) {
              return Text('Spike failed: ${snapshot.error}');
            }
            if (report == null) {
              return const CircularProgressIndicator();
            }
            return Text(
              'ABI ${report.abiVersion} reader ${report.hasReader}\n'
              'decoded: ${report.decoded}',
              key: const Key('spike-result'),
              textAlign: TextAlign.center,
            );
          },
        ),
      ),
    );
  }
}
