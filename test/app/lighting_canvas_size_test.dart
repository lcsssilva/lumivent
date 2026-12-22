import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/navigation/app_route.dart';
import 'package:lumivent/app/navigation/router.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/preferences/preferences.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

/// Window sizes (logical pixels) with the smallest canvas width each one must
/// give the LED preview; 1040x648 is the minimum window under a title bar.
const _cases = [
  (size: Size(1040, 648), minWidth: 320.0),
  (size: Size(1040, 680), minWidth: 320.0),
  (size: Size(1280, 800), minWidth: 560.0),
  (size: Size(1920, 1080), minWidth: 900.0),
];

void main() {
  late Directory tmp;
  late ConfigStore store;
  late FakeEngine engine;
  late ProviderContainer container;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-canvas-');
    store = await ConfigStore.open(tmp);
    engine = FakeEngine();
    container = appContainer(store, engine, FakeAutostart());
  });

  tearDown(() {
    container.dispose();
    tmp.deleteSync(recursive: true);
  });

  for (final language in AppLanguage.values) {
    for (final (:size, :minWidth) in _cases) {
      for (final scale in [1.0, 1.25]) {
        final name =
            '${language.name} ${size.width.toInt()}x${size.height.toInt()} '
            'text x$scale';
        testWidgets('the LED canvas stays usable: $name', (tester) async {
          container
              .read(preferencesProvider.notifier)
              .change((p) => p.copyWith(language: language));
          tester.view.physicalSize = size;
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
          container.read(routerProvider).go(AppRoute.lighting.path);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull);

          final canvas = find.byKey(const ValueKey('led-canvas'));
          final canvasSize = tester.getSize(canvas);
          debugPrint('canvas $name: $canvasSize');
          expect(canvasSize.width, greaterThanOrEqualTo(minWidth));
          expect(canvasSize.height, greaterThanOrEqualTo(200));

          // The whole canvas and the end of the effect library can be shown.
          final window = Offset.zero & size;
          for (final target in [
            canvas,
            find.byKey(const Key('no-installed-effects')),
          ]) {
            await tester.ensureVisible(target);
            await tester.pump();
            final rect = tester.getRect(target);
            expect(window.expandToInclude(rect), window, reason: '$target');
          }
        });
      }
    }
  }
}
