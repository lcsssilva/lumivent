import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/lighting/application/lighting_notifier.dart';
import 'package:lumivent/features/lighting/application/messages/lighting_status.dart';
import 'package:lumivent/features/lighting/application/status/light_output_delivery.dart';
import 'package:lumivent/features/lighting/application/status/light_output_state.dart';
import 'package:lumivent/features/lighting/application/status/light_output_status.dart';
import 'package:lumivent/features/lighting/domain/config/lighting_config.dart';
import 'package:lumivent/features/lighting/domain/light_device.dart';
import 'package:lumivent/features/lighting/infrastructure/alv2_fan_hardware_modes.dart';
import 'package:lumivent/features/lighting/presentation/view_models/device_output_phase.dart';
import 'package:lumivent/features/lighting/presentation/view_models/lighting_view_model.dart';
import 'package:lumivent/features/lighting/presentation/views/lighting_view.dart';
import 'package:lumivent/features/preferences/application/preferences_notifier.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/memory_lighting_repository.dart';
import '../../support/memory_preferences_repository.dart';

const _pending = LightOutputStatus(LightOutputState.ok);
const _sent = LightOutputStatus(
  LightOutputState.ok,
  delivery: LightOutputDelivery.sent,
);
const _down = LightOutputStatus(
  LightOutputState.unavailable,
  issue: LightOutputIssue.ite,
);

void main() {
  late FakeEngine engine;
  late MemoryLightingRepository repo;
  late ProviderContainer container;

  setUp(() {
    engine = FakeEngine();
    repo = MemoryLightingRepository();
    container = ProviderContainer(
      overrides: [
        engineProvider.overrideWithValue(engine),
        lightingRepositoryProvider.overrideWithValue(repo),
        fanHardwareModesProvider.overrideWithValue(alv2FanHardwareModes),
        preferencesRepositoryProvider.overrideWithValue(
          MemoryPreferencesRepository(),
        ),
      ],
    );
  });
  tearDown(() => container.dispose());

  Future<void> pump(
    WidgetTester tester, {
    AppStrings strings = AppStrings.pt,
    Size size = const Size(1040, 680),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: AppStringsScope(
          strings: strings,
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: const Scaffold(body: LightingView()),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  void emit(Map<LightDeviceId, LightOutputStatus> devices) =>
      engine.emit(LightingStatus(devices, fps: 30));

  /// Selects through the view model: the strip scrolls sideways, so most
  /// devices are off-screen at this width.
  Future<void> select(WidgetTester tester, LightDeviceId id) async {
    container.read(lightingViewModelProvider.notifier).selectDevice(id);
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 50));
    // The debounced save of a config edit.
    await tester.pump(const Duration(seconds: 1));
  }

  group('phases', () {
    test('each engine status maps to one phase', () async {
      container.listen(lightingViewModelProvider, (_, _) {});
      expect(
        container
            .read(lightingViewModelProvider)
            .outputPhase(LightDeviceId.gpu),
        DeviceOutputPhase.waiting,
      );
      engine.emit(
        LightingStatus({
          LightDeviceId.gpu: _pending,
          LightDeviceId.ram1: _sent,
          LightDeviceId.chassis: _down,
          LightDeviceId.ram2: const LightOutputStatus(
            LightOutputState.unsupported,
          ),
        }, fps: 30),
      );
      await Future<void>.delayed(Duration.zero);
      final ui = container.read(lightingViewModelProvider);
      expect(ui.outputPhase(LightDeviceId.gpu), DeviceOutputPhase.pending);
      expect(ui.outputPhase(LightDeviceId.ram1), DeviceOutputPhase.sent);
      expect(
        ui.outputPhase(LightDeviceId.chassis),
        DeviceOutputPhase.unavailable,
      );
      expect(ui.outputPhase(LightDeviceId.ram2), DeviceOutputPhase.unsupported);
      expect(
        ui.outputPhase(LightDeviceId.motherboard),
        DeviceOutputPhase.waiting,
      );
    });

    test('an unavailable device is never pending or sent', () async {
      container.listen(lightingViewModelProvider, (_, _) {});
      engine.emit(
        LightingStatus({
          // Even a stale "sent" on a device that dropped must not show.
          LightDeviceId.gpu: const LightOutputStatus(
            LightOutputState.unavailable,
            delivery: LightOutputDelivery.sent,
          ),
        }, fps: 30),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        container
            .read(lightingViewModelProvider)
            .outputPhase(LightDeviceId.gpu),
        DeviceOutputPhase.unavailable,
      );
    });

    test('a device is off by configuration, not by failure', () {
      container.listen(lightingViewModelProvider, (_, _) {});
      final ui = container.read(lightingViewModelProvider);
      expect(ui.isTurnedOff(LightDeviceId.gpu), isFalse);
      container
          .read(lightingProvider.notifier)
          .update(
            (c) => c.withDevice(
              LightDeviceId.gpu,
              c.device(LightDeviceId.gpu).copyWith(enabled: false),
            ),
          );
      final next = container.read(lightingViewModelProvider);
      expect(next.isTurnedOff(LightDeviceId.gpu), isTrue);
      expect(next.isTurnedOff(LightDeviceId.chassis), isFalse);
      container
          .read(lightingProvider.notifier)
          .update((c) => c.copyWith(argbOff: true));
      expect(
        container
            .read(lightingViewModelProvider)
            .isTurnedOff(LightDeviceId.chassis),
        isTrue,
      );
    });
  });

  group('lighting screen', () {
    testWidgets('lists unavailable, applying and sent next to the devices', (
      tester,
    ) async {
      await pump(tester);
      emit({
        LightDeviceId.chassis: _down,
        LightDeviceId.motherboard: _pending,
        LightDeviceId.ram1: _sent,
      });
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('phase-chassis')),
          matching: find.text('Indisponível'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('phase-motherboard')),
          matching: find.text('Aplicando…'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('phase-ram1')),
          matching: find.text('Enviado'),
        ),
        findsOneWidget,
      );
      // Not reported yet: no phase line, only the dot.
      expect(find.byKey(const ValueKey('phase-ram2')), findsNothing);
      // Sent is not presented as confirmed by the device.
      expect(
        find.byTooltip(AppStrings.pt.lighting.deliverySentHint),
        findsWidgets,
      );
      expect(find.textContaining('Confirmado'), findsNothing);
    });

    testWidgets('the selected device explains sent as not confirmed', (
      tester,
    ) async {
      await pump(tester);
      emit({LightDeviceId.ram1: _sent});
      await tester.pump(const Duration(milliseconds: 50));
      await select(tester, LightDeviceId.ram1);

      final note = find.byKey(const ValueKey('device-output-note'));
      expect(note, findsOneWidget);
      expect(
        find.descendant(of: note, matching: find.text('Enviado')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: note,
          matching: find.text(AppStrings.pt.lighting.deliverySentHint),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the selected device shows why it is unavailable', (
      tester,
    ) async {
      await pump(tester);
      emit({LightDeviceId.chassis: _down});
      await tester.pump(const Duration(milliseconds: 50));
      await select(tester, LightDeviceId.chassis);

      final note = find.byKey(const ValueKey('device-output-note'));
      expect(
        find.descendant(
          of: note,
          matching: find.text(AppStrings.pt.lighting.outputIte),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a device turned off by the settings says so, not failure', (
      tester,
    ) async {
      repo.config = LightingConfig().withDevice(
        LightDeviceId.ram2,
        LightingConfig().device(LightDeviceId.ram2).copyWith(enabled: false),
      );
      await pump(tester);
      emit({LightDeviceId.ram2: _sent});
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('off-ram2')),
          matching: find.text('Desligado nas configurações'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('off-ram1')), findsNothing);
      // The off device still reports its delivery: the off write was sent.
      expect(find.byKey(const ValueKey('phase-ram2')), findsOneWidget);
      expect(find.text('Indisponível'), findsNothing);

      await select(tester, LightDeviceId.ram2);
      expect(find.byKey(const ValueKey('device-off-note')), findsOneWidget);
    });

    testWidgets('the global ARGB off marks every device as off', (
      tester,
    ) async {
      repo.config = LightingConfig(argbOff: true);
      await pump(tester);
      expect(find.byKey(const ValueKey('off-gpu')), findsOneWidget);
      expect(find.byKey(const ValueKey('off-chassis')), findsOneWidget);
    });

    testWidgets('the canvas is a preview and works without any device', (
      tester,
    ) async {
      // No status at all, as when the backend does not answer.
      await pump(tester);
      expect(find.text('Prévia 320×200'), findsOneWidget);
      expect(find.byKey(const ValueKey('preview-note')), findsOneWidget);
      expect(find.byKey(const ValueKey('led-canvas')), findsOneWidget);
      expect(find.text('Canvas 320×200'), findsNothing);

      // Every device unavailable: the preview and its effect library stay.
      emit({for (final id in LightDeviceId.values) id: _down});
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const ValueKey('led-canvas')), findsOneWidget);
      expect(find.byKey(const ValueKey('effect-solid')), findsOneWidget);
      final chip = find.byKey(const ValueKey('effect-spectrum'));
      await tester.ensureVisible(chip);
      await tester.pump();
      await tester.tap(chip);
      await settle(tester);
      expect(container.read(lightingProvider).effectId, 'spectrum');
    });

    testWidgets('English smoke test of the states', (tester) async {
      await pump(tester, strings: AppStrings.en);
      emit({
        LightDeviceId.chassis: _down,
        LightDeviceId.motherboard: _pending,
        LightDeviceId.ram1: _sent,
      });
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Preview 320×200'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Applying…'), findsOneWidget);
      expect(find.text('Sent'), findsOneWidget);
      await select(tester, LightDeviceId.ram1);
      expect(
        find.text(AppStrings.en.lighting.deliverySentHint),
        findsOneWidget,
      );
    });

    for (final strings in [AppStrings.pt, AppStrings.en]) {
      testWidgets(
        'no overflow at 1040x680 with every state (${strings.runtimeType})',
        (tester) async {
          repo.config = LightingConfig(argbOff: true);
          await pump(tester, strings: strings);
          emit({
            LightDeviceId.alv2Group1: _sent,
            LightDeviceId.alv2Group2: _pending,
            LightDeviceId.chassis: _down,
            LightDeviceId.motherboard: _sent,
            LightDeviceId.ram1: _pending,
            LightDeviceId.gpu: _down,
          });
          await tester.pump(const Duration(milliseconds: 50));
          expect(tester.takeException(), isNull);
          for (final id in [
            LightDeviceId.chassis,
            LightDeviceId.ram1,
            LightDeviceId.motherboard,
          ]) {
            await select(tester, id);
            expect(tester.takeException(), isNull, reason: id.name);
          }
          await tester.pump(const Duration(seconds: 1));
        },
      );
    }
  });
}
