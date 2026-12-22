import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/desktop/desktop_actions.dart';
import 'package:lumivent/app/navigation/router.dart';
import 'package:lumivent/app/ui_language_binding.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/engine/engine_api.dart';
import 'package:lumivent/core/engine/isolate_engine.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/alerts/alerts_infrastructure.dart'
    show AlertsModule;
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/fans/fans_infrastructure.dart'
    show FansModule;
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/lighting/application/lighting_notifier.dart'
    show fanHardwareModesProvider;
import 'package:lumivent/features/lighting/lighting_infrastructure.dart'
    show LightingModule, encodeLightingConfig;
import 'package:lumivent/features/lighting/infrastructure/alv2_fan_hardware_modes.dart';
import 'package:lumivent/features/lighting/infrastructure/effect_import/file_effect_importer.dart';
import 'package:lumivent/features/lighting/infrastructure/effect_import/file_effect_library.dart';
import 'package:lumivent/features/lighting/infrastructure/html_effects/html_effect_runtime_factory.dart';
import 'package:lumivent/features/monitoring/application/sensors_stale_notifier.dart';
import 'package:lumivent/features/preferences/infrastructure/preferences_codec.dart';
import 'package:lumivent/features/preferences/preferences.dart';
import 'package:lumivent/features/preferences/preferences_infrastructure.dart'
    show PreferencesModule;
import 'package:lumivent/features/profiles/infrastructure/profiles_codec.dart';
import 'package:lumivent/features/profiles/profiles.dart';
import 'package:lumivent/features/profiles/profiles_infrastructure.dart'
    show ProfilesModule;
import 'package:lumivent/features/system/system.dart';

import '../app/fake_autostart.dart';
import '../app/fake_desktop.dart';
import '../features/explore/fake_effect_library.dart';
import '../features/system/fixed_diagnostics.dart';
import '../support/recording_desktop_notifier.dart';
import 'golden_engine.dart';

/// A running app for one golden capture, with fixed clocks, deterministic
/// events, seeded configuration, and a clean shutdown.
typedef GoldenApp = ({
  ProviderContainer container,
  GoldenEngine engine,
  ConfigStore store,
  Future<void> Function() stop,
});

/// Loads the real interface fonts into the test binding. Without this the
/// engine renders Ahem boxes and icons are missing, which makes goldens
/// useless as visual references.
Future<void> loadGoldenFonts() async {
  final inter = FontLoader('Inter');
  for (final weight in const ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(_fontFile('assets/fonts/inter/Inter-$weight.ttf'));
  }
  await inter.load();

  // Device detail lines ask for 'monospace', which the test binding does not
  // register (they would render as solid blocks). A bundled file is used
  // instead of a system font so the pixels are the same on any machine.
  final monospace = FontLoader('monospace')
    ..addFont(_fontFile('assets/fonts/inter/Inter-Regular.ttf'));
  await monospace.load();

  final root = _flutterRoot();
  final iconFont = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (!iconFont.existsSync()) {
    throw StateError('MaterialIcons font not found at ${iconFont.path}');
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      iconFont.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
    );
  await icons.load();
}

Future<ByteData> _fontFile(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    throw StateError('Font not found at $path');
  }
  return file.readAsBytes().then((bytes) => ByteData.sublistView(bytes));
}

String _flutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) return env;
  // .../flutter/bin/cache/dart-sdk/bin/dart -> .../flutter
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 4; i++) {
    dir = dir.parent;
  }
  return dir.path;
}

/// Environment checks of a fully set up system, with packaged default paths so
/// nothing is read from the machine running the test.
const _environmentChecks = [
  DiagnosticCheck(
    DiagnosticId.udevRules,
    CheckState.ok,
    UdevRulesData(installed: true),
  ),
  DiagnosticCheck(
    DiagnosticId.boardSensors,
    CheckState.ok,
    BoardSensorsData(['it8689', 'it8792']),
  ),
  DiagnosticCheck(
    DiagnosticId.memorySmbus,
    CheckState.ok,
    MemorySmbusData(bus: 'i2c-0'),
  ),
  DiagnosticCheck(
    DiagnosticId.memoryTemperature,
    CheckState.ok,
    MemoryTemperatureData(driver: 'spd5118'),
  ),
  DiagnosticCheck(
    DiagnosticId.nvmeHelper,
    CheckState.ok,
    NvmeHelperData(
      path: '/usr/lib/lumivent/lumivent-nvme-smart',
      hasCaps: true,
    ),
  ),
];

/// The wiring of `appContainer` without its two sources of machine data:
/// the effect library of this user and the environment diagnostics. A provider
/// cannot be overridden twice, so the list is spelled out here.
ProviderContainer _goldenContainer(
  ConfigStore store,
  EngineApi engine, {
  required Directory effectsDir,
  required List<Override> overrides,
}) => ProviderContainer(
  overrides: [
    engineProvider.overrideWithValue(engine),
    configStoreProvider.overrideWithValue(store),
    ...PreferencesModule.overrides(store),
    lightingRepositoryProvider.overrideWithValue(
      LightingModule.repository(store),
    ),
    fanHardwareModesProvider.overrideWithValue(alv2FanHardwareModes),
    effectLibraryProvider.overrideWithValue(FakeEffectLibrary([])),
    effectImporterProvider.overrideWithValue(
      FileEffectImporter(FileEffectLibrary(effectsDir)),
    ),
    effectRuntimeFactoryProvider.overrideWithValue(HtmlEffectRuntimeFactory()),
    ...FansModule.overrides(store),
    ...ProfilesModule.overrides(store),
    ...AlertsModule.overrides(store, notifier: RecordingDesktopNotifier()),
    uiLanguageFromPreferences(),
    autostartServiceProvider.overrideWithValue(FakeAutostart()),
    environmentDiagnosticsProvider.overrideWithValue(
      const FixedDiagnostics(_environmentChecks),
    ),
    desktopActionsProvider.overrideWithValue(FakeDesktop()),
    ...overrides,
  ],
);

/// Lighting matching [GoldenEngine]: all four hub ports report RPM, so no
/// port change is detected and no notice covers the screens.
LightingConfig _goldenLighting({double brightness = 1}) => LightingConfig(
  brightness: brightness,
  alv2Ports: const [0, 1, 2, 3],
  fanQuantity: const [3, 3, 3, 1],
);

List<Profile> _goldenProfiles() {
  final defaults = FansConfig.defaults();
  final quiet = defaults.replaced(
    FanGroupConfig(
      group: 0,
      name: '',
      preset: FanPreset.fixed,
      fixedPercent: 30,
    ),
  );
  return [
    Profile(
      id: 'gaming',
      name: 'Gaming',
      savedAt: GoldenEngine.now.subtract(const Duration(days: 1)),
      fans: defaults,
      lighting: _goldenLighting(),
    ),
    Profile(
      id: 'silent',
      name: 'Silent',
      savedAt: GoldenEngine.now.subtract(const Duration(days: 3)),
      fans: quiet,
      lighting: _goldenLighting(brightness: .6),
    ),
  ];
}

/// Starts the full app over [GoldenEngine] at [location] with [theme] fixed.
Future<GoldenApp> startGoldenApp(
  WidgetTester tester, {
  required AppThemeMode theme,
  required Size size,
  required String location,
  List<Override> overrides = const [],
}) async {
  // ConfigStore does real file I/O; run it outside the fake-async test zone.
  final setup = await tester.runAsync(() async {
    final tmp = Directory.systemTemp.createTempSync('lumivent-golden-');
    final store = await ConfigStore.open(tmp);
    await store.saveSection(
      'preferences',
      encodePreferences(
        Preferences(language: AppLanguage.en, themeMode: theme),
      ),
    );
    await store.saveSection(
      'lighting',
      encodeLightingConfig(_goldenLighting()),
    );
    await store.saveSection('profiles', encodeProfiles(_goldenProfiles()));
    return (tmp: tmp, store: store);
  });
  final tmp = setup!.tmp;
  final engine = GoldenEngine();
  final container = _goldenContainer(
    setup.store,
    engine,
    effectsDir: Directory('${tmp.path}/effects'),
    overrides: [
      sensorClockProvider.overrideWithValue(() => GoldenEngine.now),
      alertsClockProvider.overrideWithValue(() => GoldenEngine.now),
      profilesClockProvider.overrideWithValue(() => GoldenEngine.now),
      ...overrides,
    ],
  );

  var stopped = false;
  Future<void> stop() async {
    if (stopped) return;
    stopped = true;
    container.dispose();
    await engine.shutdown();
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  }

  addTearDown(stop);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const RepaintBoundary(
        key: ValueKey('golden-root'),
        child: WeApp(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));

  container.read(routerProvider).go(location);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 150));

  return (container: container, engine: engine, store: setup.store, stop: stop);
}

/// Unmounts the app before the container is disposed, so tickers and
/// auto-disposed timers stop inside the test body.
Future<void> stopGoldenApp(WidgetTester tester, GoldenApp app) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await _drainWrites(tester, app.store);
  await app.stop();
}

/// Waits for pending configuration writes before their directory is removed.
/// The writes start in the fake-async zone but are real file I/O, so real time
/// and pumps must alternate: awaiting the flush alone would never complete.
Future<void> _drainWrites(WidgetTester tester, ConfigStore store) async {
  var drained = false;
  Object? failure;
  unawaited(
    store
        .flush()
        .then<void>((_) {}, onError: (Object error) => failure = error)
        .whenComplete(() => drained = true),
  );
  for (var i = 0; i < 200 && !drained; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
  }
  expect(drained, isTrue, reason: 'configuration writes did not finish');
  expect(failure, isNull, reason: 'a configuration write failed');
}
