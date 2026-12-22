import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/engine/engine_provider.dart';
import '../domain/hardware_mode/fan_hardware_mode.dart';
import '../domain/config/lighting_config.dart';
import '../domain/config/lighting_config_repository.dart';
import 'messages/set_argb_off.dart';
import 'messages/set_lighting_config.dart';
import 'messages/identify_fan_group.dart';

final lightingRepositoryProvider = Provider<LightingConfigRepository>(
  (ref) => throw UnimplementedError('lightingRepositoryProvider'),
);

/// Names of the AL V2 hub groups (index = group 0–3) on the lighting screen.
/// The app wires it to the names set on the fans page; an empty name falls
/// back to the catalog's default group name.
final fanGroupNamesProvider = Provider<List<String>>((ref) => const []);

/// Firmware modes of the AL V2 fan hub, wired by the lighting module from the
/// devices driver.
final fanHardwareModesProvider = Provider<List<FanHardwareMode>>(
  (ref) => throw UnimplementedError('fanHardwareModesProvider'),
);

/// Lighting configuration: every change goes to the engine immediately; the
/// save is debounced, because the canvas editor and the sliders change the
/// config on every pointer move.
class LightingNotifier extends Notifier<LightingConfig> {
  static const saveDelay = Duration(milliseconds: 500);

  Timer? _saveTimer;

  /// Config waiting for the debounce. Kept here because the dispose callback
  /// cannot read the notifier state or other providers.
  LightingConfig? _unsaved;
  late LightingConfigRepository _repository;

  @override
  LightingConfig build() {
    _repository = ref.read(lightingRepositoryProvider);
    ref.onDispose(savePending);
    return _repository.load();
  }

  /// Turns all ARGB off/on: saves right away and notifies the engine.
  void setArgbOff(bool off) {
    if (state.argbOff == off) return;
    state = state.copyWith(argbOff: off);
    ref.read(engineProvider).send(SetArgbOff(off));
    _cancelPendingSave();
    _save(state);
  }

  /// Applies [change] to the current config (no-op if nothing changed).
  void update(LightingConfig Function(LightingConfig current) change) {
    final next = change(state);
    if (next == state) return;
    state = next;
    ref.read(engineProvider).send(SetLightingConfig(next));
    _saveTimer?.cancel();
    _unsaved = next;
    _saveTimer = Timer(saveDelay, savePending);
  }

  /// Applies the behavior of a saved profile
  /// ([LightingConfigX.withBehaviorOf]): one engine command and a save right
  /// away. A pending debounced save is dropped first, because the applied
  /// config replaces it.
  void applyBehaviorOf(LightingConfig profile) {
    final next = state.withBehaviorOf(profile);
    _cancelPendingSave();
    if (next != state) {
      state = next;
      ref.read(engineProvider).send(SetLightingConfig(next));
    }
    _save(state);
  }

  /// Reloads the saved config (after an import) and hands it to the engine.
  /// A pending debounced save is dropped: it would overwrite the import.
  void reload() {
    _cancelPendingSave();
    state = ref.read(lightingRepositoryProvider).load();
    ref.read(engineProvider).send(SetLightingConfig(state));
  }

  /// Pings a fan group (0–3) so the user can find it.
  void identify(int hubGroup) =>
      ref.read(engineProvider).send(IdentifyFanGroup(hubGroup));

  /// Saves a change still waiting for the debounce right away (quit,
  /// dispose). Does nothing when every change is already saved.
  void savePending() {
    final pending = _unsaved;
    _cancelPendingSave();
    if (pending != null) _save(pending);
  }

  void _cancelPendingSave() {
    _saveTimer?.cancel();
    _unsaved = null;
  }

  void _save(LightingConfig config) => _repository
      .save(config)
      // The store names the section and notifies the user; the cause and
      // stack trace are logged for troubleshooting.
      .catchError((Object e, StackTrace s) => debugPrint('$e\n$s'));
}

final lightingProvider = NotifierProvider<LightingNotifier, LightingConfig>(
  LightingNotifier.new,
);
