import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/lighting/application/lighting_notifier.dart';
import 'package:lumivent/features/lighting/infrastructure/alv2_fan_hardware_modes.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/preferences/application/preferences_notifier.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/memory_lighting_repository.dart';
import '../../support/memory_preferences_repository.dart';
import '../explore/explore_fixtures.dart';
import '../explore/fake_effect_library.dart';

void main() {
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester,
    FakeEffectLibrary library, {
    AppStrings? strings,
  }) async {
    tester.view.physicalSize = const Size(1500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        engineProvider.overrideWithValue(FakeEngine()),
        lightingRepositoryProvider.overrideWithValue(
          MemoryLightingRepository(),
        ),
        fanHardwareModesProvider.overrideWithValue(alv2FanHardwareModes),
        preferencesRepositoryProvider.overrideWithValue(
          MemoryPreferencesRepository(),
        ),
        effectLibraryProvider.overrideWithValue(library),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: AppStringsScope(
          strings: strings ?? AppStrings.pt,
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: const Scaffold(body: LightingView()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('without installed effects the library points to importing', (
    tester,
  ) async {
    await pump(tester, FakeEffectLibrary([]));
    expect(find.text(AppStrings.pt.lighting.importEffectsHint), findsOneWidget);
  });

  testWidgets('installed effects are chosen unless they cannot run', (
    tester,
  ) async {
    await pump(
      tester,
      FakeEffectLibrary([
        installedEffect('rain', 'Rain'),
        installedEffect(
          'screen',
          'Screen Capture',
          support: EffectSupport.unsupported,
        ),
      ]),
    );
    expect(find.byKey(const Key('no-installed-effects')), findsNothing);
    final chip = find.byKey(ValueKey('effect-${htmlEffectId('screen')}'));
    expect(tester.widget<ChoiceChip>(chip).onSelected, isNull);

    final rain = find.byKey(ValueKey('effect-${htmlEffectId('rain')}'));
    await tester.ensureVisible(rain);
    await tester.tap(rain);
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(lightingProvider).effectId, htmlEffectId('rain'));
  });

  testWidgets('English smoke test', (tester) async {
    final en = AppStrings.en;
    await pump(tester, FakeEffectLibrary([]), strings: en);
    expect(find.text(en.lighting.importEffectsHint), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 1));
  });
}
