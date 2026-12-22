import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/fan_ports/fan_port_change.dart';
import 'package:lumivent/app/fan_ports/fan_ports_notifier.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/persistence/config_store.dart';

import 'app_container.dart';
import '../fake_engine.dart';
import 'fake_autostart.dart';
import 'fake_fan_ports_notifier.dart';

void main() {
  late Directory tmp;
  late ConfigStore store;
  late ProviderContainer container;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-fan-port-');
    store = await ConfigStore.open(tmp);
    container = appContainer(
      store,
      FakeEngine(),
      FakeAutostart(),
      overrides: [fanPortsProvider.overrideWith(FakeFanPortsNotifier.new)],
    );
  });

  tearDown(() {
    container.dispose();
    tmp.deleteSync(recursive: true);
  });

  testWidgets('a moved fan port names the old port before the new one', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const WeApp()),
    );

    final notifier =
        container.read(fanPortsProvider.notifier) as FakeFanPortsNotifier;
    notifier.publish(const FanPortChange(port: 0, from: 2));
    await tester.pump();

    // The message reads "from port 2 ... on port 0"; the swapped order was a
    // real regression, so the assertion checks both positions in the sentence.
    expect(
      find.textContaining('The fans of hub port 2 are now on port 0'),
      findsOneWidget,
    );
  });
}
