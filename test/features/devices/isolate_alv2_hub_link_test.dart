import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/devices/infrastructure/drivers/alv2/alv2_hub_command.dart';
import 'package:lumivent/features/devices/infrastructure/drivers/alv2/alv2_hub_request.dart';
import 'package:lumivent/features/devices/infrastructure/drivers/alv2/isolate_alv2_hub_link.dart';

/// Fake worker (no device) that dies when it receives its first request.
Future<void> _dyingWorker(SendPort toEngine) async {
  final rx = ReceivePort();
  toEngine.send(rx.sendPort);
  await rx.firstWhere((m) => m is Alv2HubRequest);
  Isolate.exit();
}

void main() {
  test('requests fail, not hang, once the worker isolate dies', () async {
    final link = IsolateAlv2HubLink(workerMain: _dyingWorker);
    addTearDown(link.dispose);
    Future<bool> send() => link
        .request(const HubSetDuty(0, 50))
        .timeout(const Duration(seconds: 5))
        .then((r) => r.ok);

    // In flight when the worker dies.
    expect(await Future.wait([send(), send()]), [false, false]);
    // Sent after it is gone.
    expect(await send(), isFalse);
  });
}
