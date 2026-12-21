import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/navigation/app_route.dart';
import 'package:lumivent/app/navigation/router.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/preferences/preferences.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

/// Window sizes of the layout matrix (logical pixels): the minimum window, the
/// default, and a full-HD screen.
const _sizes = [Size(1040, 680), Size(1280, 800), Size(1920, 1080)];

/// Height a title bar takes from the window, as in `shell_test.dart`: the
/// content area is tested at the tightest case.
const _titleBar = 32.0;

/// Text scale 1.25 is GNOME "large text".
const _scales = [1.0, 1.25];

final _snapshot = DeviceSnapshot(
  devices: const [
    DeviceInfo(
      id: 'alv2',
      kind: DeviceKind.fans,
      label: DeviceLabel.alv2Fans,
      model: 'Lian Li UNI FAN AL V2',
      status: DeviceStatus.ok,
      detail: 'firmware v0.4 · /dev/hidraw8',
    ),
    DeviceInfo(
      id: 'gpu',
      kind: DeviceKind.gpu,
      label: DeviceLabel.graphicsCard,
      model: 'Gigabyte RX 9060 XT',
      status: DeviceStatus.unsupported,
    ),
  ],
  conflicts: const ['OpenRGB'],
  scannedAt: DateTime(2026, 10, 18),
);

void main() {
  late Directory tmp;
  late ConfigStore store;
  late FakeEngine engine;
  late ProviderContainer container;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-layout-');
    store = await ConfigStore.open(tmp);
    engine = FakeEngine();
    container = appContainer(store, engine, FakeAutostart());
  });

  tearDown(() {
    container.dispose();
    tmp.deleteSync(recursive: true);
  });

  // One pumped app per language, size, and scale; it visits every destination
  // and one hardware detail page. A RenderFlex overflow is a framework
  // exception, so takeException catches it.
  for (final language in AppLanguage.values) {
    for (final size in _sizes) {
      for (final scale in _scales) {
        final name =
            '${language.name} ${size.width.toInt()}x${size.height.toInt()} '
            'text x$scale';
        testWidgets('every page fits: $name', (tester) async {
          container
              .read(preferencesProvider.notifier)
              .change((p) => p.copyWith(language: language));
          tester.view.physicalSize = Size(size.width, size.height - _titleBar);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const WeApp(),
            ),
          );
          engine.emit(DevicesChanged(_snapshot));

          final locations = [
            for (final route in AppRoute.values) route.path,
            '${AppRoute.hardware.path}/cpu',
            '${AppRoute.hardware.path}/gpu',
          ];
          for (final location in locations) {
            container.read(routerProvider).go(location);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 500));
            expect(tester.takeException(), isNull, reason: location);
          }
        });
      }
    }
  }
}
