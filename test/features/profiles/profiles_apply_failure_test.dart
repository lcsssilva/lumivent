// Applying a profile saves like any other edit: when the write fails, the
// store's failure notification reports it (nothing is reported as saved).
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/core/persistence/config_write_failure.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/fans/fans_infrastructure.dart'
    show FansModule;
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/lighting/lighting_infrastructure.dart'
    show LightingModule;
import 'package:lumivent/features/profiles/profiles.dart';
import 'package:lumivent/features/profiles/profiles_infrastructure.dart'
    show ProfilesModule;

import '../../fake_engine.dart';

void main() {
  test(
    'a failed save of an applied profile reaches the notification',
    () async {
      final tmp = Directory.systemTemp.createTempSync('lumivent-apply-fail-');
      addTearDown(() => tmp.deleteSync(recursive: true));
      // Writes fail: the configuration directory path is an existing file.
      final blocked = File('${tmp.path}/blocked')..writeAsStringSync('x');
      final store = await ConfigStore.open(Directory(blocked.path));
      final engine = FakeEngine();
      final container = ProviderContainer(
        overrides: [
          engineProvider.overrideWithValue(engine),
          ...FansModule.overrides(store),
          ...LightingModule.overrides(store),
          ...ProfilesModule.overrides(store),
        ],
      );
      addTearDown(container.dispose);
      final previous = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {};
      addTearDown(() => debugPrint = previous);
      final failures = <ConfigWriteFailure>[];
      store.writeFailures.listen(failures.add);

      container
          .read(lightingProvider.notifier)
          .update((c) => c.copyWith(brightness: .4));
      container.read(profilesProvider.notifier).saveCurrent('Dim');
      container
          .read(lightingProvider.notifier)
          .update((c) => c.copyWith(brightness: 1));
      container.read(lightingProvider.notifier).savePending();
      await expectLater(store.flush(), throwsA(isA<ConfigWriteFailure>()));
      failures.clear();
      engine.sent.clear();

      container
          .read(profilesProvider.notifier)
          .apply(container.read(profilesProvider).single.id);
      await expectLater(store.flush(), throwsA(isA<ConfigWriteFailure>()));

      // The change is in memory and in the engine; the failed saves are
      // announced, one per section.
      expect(container.read(lightingProvider).brightness, .4);
      expect(engine.sent.whereType<SetLightingConfig>(), hasLength(1));
      expect(engine.sent.whereType<SetFansConfig>(), hasLength(1));
      expect(failures.map((f) => f.section), containsAll(['fans', 'lighting']));
    },
  );
}
