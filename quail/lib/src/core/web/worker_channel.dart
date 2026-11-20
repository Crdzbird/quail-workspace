import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:quail/src/core/web/worker_messages.dart';
import 'package:web/web.dart' as web;

/// The message channel to the reader's Web Worker (ADR 0023): starts the
/// worker with its own core and pairs each reply with its request.
final class WorkerChannel {
  new _(this._worker);

  /// Starts the worker script at the `worker` URL of [urls], which loads
  /// the `script` and `wasm` URLs. Fails when the worker cannot start or
  /// load.
  static Future<WorkerChannel> start(
    ({Uri script, Uri wasm, Uri worker}) urls,
  ) async {
    final channel = WorkerChannel._(web.Worker(urls.worker.toString().toJS));
    channel._worker
      ..onmessage = channel._receive.toJS
      ..onerror = channel._fail.toJS
      ..postMessage(
        JSObject()
          ..['type'] = 'init'.toJS
          ..['script'] = urls.script.toString().toJS
          ..['wasm'] = urls.wasm.toString().toJS,
      );
    await channel._ready.future.timeout(const Duration(seconds: 20));
    return channel;
  }

  final web.Worker _worker;
  final Completer<void> _ready = Completer();
  final Map<int, Completer<JSObject>> _pending = {};
  var _next = 0;

  void _receive(web.MessageEvent event) {
    final data = event.data! as JSObject;
    final type = data.getProperty<JSString?>('type'.toJS)?.toDart;
    if (type == 'ready') {
      _ready.complete();
      return;
    }
    if (type == 'error') {
      _ready.completeError(StateError('${data['message']}'));
      return;
    }
    _pending.remove((data['id']! as JSNumber).toDartInt)?.complete(data);
  }

  void _fail(web.Event event) {
    if (!_ready.isCompleted) {
      _ready.completeError(StateError('The quail reader worker failed.'));
    }
  }

  /// Posts the message [message] builds for a new id, transferring its
  /// image, and completes with the worker's reply.
  Future<JSObject> send(JSObject Function(int id) message) {
    final id = _next++;
    final done = Completer<JSObject>();
    _pending[id] = done;
    final m = message(id);
    _worker.postMessage(m, transferOf(m));
    return done.future;
  }

  /// Stops the worker.
  void terminate() => _worker.terminate();
}
