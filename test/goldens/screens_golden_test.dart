import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/navigation/app_route.dart';
import 'package:lumivent/features/preferences/preferences.dart';

import 'golden_app.dart';

typedef _Resolution = ({String name, Size size});

const _resolutions = <_Resolution>[
  (name: '1280x800', size: Size(1280, 800)),
  (name: '1920x1080', size: Size(1920, 1080)),
];

const _themes = [AppThemeMode.light, AppThemeMode.dark];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadGoldenFonts);

  for (final theme in _themes) {
    for (final resolution in _resolutions) {
      for (final route in AppRoute.values) {
        testWidgets('${theme.name} ${resolution.name} ${route.name}', (
          tester,
        ) async {
          final app = await startGoldenApp(
            tester,
            theme: theme,
            size: resolution.size,
            location: route.path,
          );
          expect(tester.takeException(), isNull, reason: route.path);

          await expectLater(
            find.byKey(const ValueKey('golden-root')),
            matchesGoldenFile(
              'screens/${theme.name}/${resolution.name}/${route.name}.png',
            ),
          );

          await stopGoldenApp(tester, app);
        });
      }
    }
  }
}
