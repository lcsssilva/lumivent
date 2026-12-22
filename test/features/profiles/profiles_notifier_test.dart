import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/profiles.dart';

import '../../fake_engine.dart';
import '../../support/memory_lighting_repository.dart';
import '../fans/memory_fans_repository.dart';
import 'memory_profiles_repository.dart';

void main() {
  late FakeEngine engine;
  late MemoryFansRepository fansRepo;
  late MemoryLightingRepository lightingRepo;
  late MemoryProfilesRepository repo;
  late ProviderContainer container;
  late DateTime now;

  void start([List<Profile> saved = const []]) {
    now = DateTime.utc(2026, 12, 20, 9);
    engine = FakeEngine();
    fansRepo = MemoryFansRepository();
    lightingRepo = MemoryLightingRepository();
    repo = MemoryProfilesRepository(saved);
    container = ProviderContainer(
      overrides: [
        engineProvider.overrideWithValue(engine),
        fansRepositoryProvider.overrideWithValue(fansRepo),
        lightingRepositoryProvider.overrideWithValue(lightingRepo),
        profilesRepositoryProvider.overrideWithValue(repo),
        profilesClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
  }

  setUp(start);

  ProfilesNotifier notifier() => container.read(profilesProvider.notifier);
  List<Profile> profiles() => container.read(profilesProvider);

  /// Tunes fans and lighting so they differ from the defaults.
  void tune({int percent = 80, double brightness = .5}) {
    container
        .read(fansProvider.notifier)
        .updateGroup(
          container
              .read(fansProvider)[1]
              .copyWith(preset: FanPreset.fixed, fixedPercent: percent * 1.0),
        );
    container
        .read(lightingProvider.notifier)
        .update((c) => c.copyWith(brightness: brightness));
  }

  group('saving', () {
    test('snapshots the current fans and lighting and persists them', () {
      tune();

      expect(notifier().saveCurrent('  Night '), isNull);

      final saved = profiles().single;
      expect(saved.name, 'Night');
      expect(saved.savedAt, now);
      expect(saved.fans[1].fixedPercent, 80);
      expect(saved.lighting.brightness, .5);
      expect(repo.saves, 1);
      expect(repo.profiles.single.id, saved.id);
    });

    test('refuses an empty, long, or repeated name without saving', () {
      expect(notifier().saveCurrent(' '), ProfileIssue.empty);
      expect(
        notifier().saveCurrent('x' * (maxProfileNameLength + 1)),
        ProfileIssue.tooLong,
      );
      expect(notifier().saveCurrent('Night'), isNull);
      expect(notifier().saveCurrent('night'), ProfileIssue.duplicate);
      expect(profiles(), hasLength(1));
      expect(repo.saves, 1);
    });

    test('stops at the limit', () {
      for (var i = 0; i < maxProfiles; i++) {
        expect(notifier().saveCurrent('Profile $i'), isNull);
      }
      expect(notifier().saveCurrent('One more'), ProfileIssue.limitReached);
      expect(profiles(), hasLength(maxProfiles));
      expect(repo.saves, maxProfiles);
    });

    test('profiles saved in the same instant get distinct ids', () {
      notifier().saveCurrent('A');
      notifier().saveCurrent('B');
      expect({for (final p in profiles()) p.id}, hasLength(2));
    });

    test('the list is sorted by name ignoring case', () {
      notifier().saveCurrent('beta');
      notifier().saveCurrent('Alpha');
      notifier().saveCurrent('Gamma');
      expect(profiles().map((p) => p.name), ['Alpha', 'beta', 'Gamma']);
    });
  });

  group('editing', () {
    setUp(() {
      notifier().saveCurrent('Night');
      notifier().saveCurrent('Day');
    });

    String idOf(String name) => profiles().firstWhere((p) => p.name == name).id;

    test('rename validates against the other profiles only', () {
      final id = idOf('Night');
      expect(notifier().rename(id, 'day'), ProfileIssue.duplicate);
      expect(notifier().rename(id, ''), ProfileIssue.empty);
      expect(notifier().rename(id, 'NIGHT'), isNull);
      expect(notifier().rename(id, ' Late '), isNull);
      expect(profiles().map((p) => p.name), ['Day', 'Late']);
      expect(repo.profiles.map((p) => p.name), ['Day', 'Late']);
    });

    test('update replaces the settings and the date, not the name', () {
      final id = idOf('Night');
      tune(percent: 55, brightness: .2);
      now = DateTime.utc(2026, 12, 21);

      notifier().updateFromCurrent(id);

      final night = profiles().firstWhere((p) => p.id == id);
      expect(night.name, 'Night');
      expect(night.savedAt, now);
      expect(night.fans[1].fixedPercent, 55);
      expect(night.lighting.brightness, .2);
      expect(
        profiles().firstWhere((p) => p.name == 'Day').lighting.brightness,
        1,
      );
    });

    test('delete removes only that profile', () {
      notifier().delete(idOf('Night'));
      expect(profiles().map((p) => p.name), ['Day']);
      expect(repo.profiles.map((p) => p.name), ['Day']);
    });

    test('an unknown id changes nothing', () {
      final saves = repo.saves;
      notifier().rename('nope', 'X');
      notifier().updateFromCurrent('nope');
      notifier().apply('nope');
      expect(repo.saves, saves);
      expect(engine.sent.whereType<SetFansConfig>(), isEmpty);
    });
  });

  group('apply', () {
    test('sends one command per feature and saves both', () {
      tune(percent: 80, brightness: .5);
      notifier().saveCurrent('Loud');
      final id = profiles().single.id;
      tune(percent: 30, brightness: 1);
      engine.sent.clear();
      final fansSaves = fansRepo.saves, lightingSaves = lightingRepo.saves;

      notifier().apply(id);

      expect(container.read(fansProvider)[1].fixedPercent, 80);
      expect(container.read(lightingProvider).brightness, .5);
      expect(engine.sent.whereType<SetFansConfig>(), hasLength(1));
      expect(engine.sent.whereType<SetLightingConfig>(), hasLength(1));
      expect(fansRepo.saves, fansSaves + 1);
      expect(lightingRepo.saves, lightingSaves + 1);
      expect(fansRepo.config[1].fixedPercent, 80);
      expect(lightingRepo.config.brightness, .5);
    });

    test('keeps the physical setup of the moment', () {
      tune();
      notifier().saveCurrent('Loud');
      final id = profiles().single.id;
      container
          .read(fansProvider.notifier)
          .updateGroup(
            container
                .read(fansProvider)[1]
                .copyWith(name: 'Bottom', size: FanSize.mm120),
          );
      container
          .read(lightingProvider.notifier)
          .update((c) => c.withFanQuantity(1, 5));

      notifier().apply(id);

      expect(container.read(fansProvider)[1].name, 'Bottom');
      expect(container.read(fansProvider)[1].size, FanSize.mm120);
      expect(container.read(fansProvider)[1].fixedPercent, 80);
      expect(container.read(lightingProvider).fanQuantity[1], 5);
    });

    test('drops a pending lighting save that would overwrite it', () async {
      tune(brightness: .5);
      notifier().saveCurrent('Half');
      final id = profiles().single.id;
      await Future<void>.delayed(
        LightingNotifier.saveDelay + const Duration(milliseconds: 100),
      );
      container
          .read(lightingProvider.notifier)
          .update((c) => c.copyWith(brightness: .9));
      final saves = lightingRepo.saves;

      notifier().apply(id);
      await Future<void>.delayed(
        LightingNotifier.saveDelay + const Duration(milliseconds: 100),
      );

      // One save with the applied config; the .9 edit never reaches disk.
      expect(lightingRepo.saves, saves + 1);
      expect(lightingRepo.config.brightness, .5);
    });
  });

  group('matching', () {
    test('a profile matches until something it holds changes', () {
      tune();
      notifier().saveCurrent('Loud');
      final profile = profiles().single;
      bool matches() => profile.matches(
        container.read(fansProvider),
        container.read(lightingProvider),
      );
      expect(matches(), isTrue);

      container
          .read(lightingProvider.notifier)
          .update((c) => c.copyWith(brightness: .1));
      expect(matches(), isFalse);

      notifier().apply(profile.id);
      expect(matches(), isTrue);

      container
          .read(fansProvider.notifier)
          .updateGroup(
            container.read(fansProvider)[1].copyWith(fixedPercent: 20),
          );
      expect(matches(), isFalse);
    });

    test('physical edits do not break the match', () {
      tune();
      notifier().saveCurrent('Loud');
      final profile = profiles().single;
      container
          .read(lightingProvider.notifier)
          .update((c) => c.withFanQuantity(2, 6));
      container
          .read(fansProvider.notifier)
          .updateGroup(container.read(fansProvider)[2].copyWith(name: 'Mid'));
      expect(
        profile.matches(
          container.read(fansProvider),
          container.read(lightingProvider),
        ),
        isTrue,
      );
    });
  });

  group('hub port moves', () {
    test('saved profiles follow the fans to the other port', () {
      container
          .read(fansProvider.notifier)
          .updateGroup(
            container
                .read(fansProvider)[2]
                .copyWith(preset: FanPreset.fixed, fixedPercent: 75),
          );
      container
          .read(lightingProvider.notifier)
          .update(
            (c) => c.withAlv2Hardware(2, (hw) => hw.copyWith(mode: 'Rainbow')),
          );
      notifier().saveCurrent('Loud');
      final saves = repo.saves;

      notifier().portMoved(2, 0);

      final p = profiles().single;
      expect(p.fans[0].fixedPercent, 75);
      expect(p.fans[0].preset, FanPreset.fixed);
      expect(p.lighting.alv2Hardware[0].mode, 'Rainbow');
      expect(repo.saves, saves + 1);
    });

    test('with no profile nothing is saved', () {
      notifier().portMoved(2, 0);
      expect(repo.saves, 0);
    });
  });

  test('reload reads what the store holds now', () {
    notifier().saveCurrent('Night');
    repo.profiles = [];
    notifier().reload();
    expect(profiles(), isEmpty);
  });
}
