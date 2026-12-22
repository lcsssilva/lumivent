import 'dart:async';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/lighting/application/messages/lighting_status.dart';
import 'package:lumivent/features/lighting/application/messages/set_argb_off.dart';
import 'package:lumivent/features/lighting/application/messages/set_lighting_config.dart';
import 'package:lumivent/features/lighting/application/status/light_output_delivery.dart';
import 'package:lumivent/features/lighting/application/status/light_output_state.dart';
import 'package:lumivent/features/lighting/domain/config/lighting_config.dart';
import 'package:lumivent/features/lighting/domain/light_device.dart';

import 'fake_outputs.dart';
import 'lighting_engine_rig.dart';
import 'lighting_engine_test.dart' show fixedConfig, hardwareModes, withModes;

LightOutputDelivery deliveryOf(LightingEngineRig rig, LightDeviceId id) =>
    rig.lastStatus.devices[id]!.delivery;

/// Devices that have a fan or an output of their own in the default config.
final _all = LightDeviceId.values;

bool _allSent(LightingStatus s) =>
    s.devices.values.every((d) => d.delivery == LightOutputDelivery.sent);

void main() {
  const settle = Duration(milliseconds: 400);

  testWidgets('every family goes from pending to sent with canvas colors', (
    tester,
  ) async {
    final rig = LightingEngineRig(
      tester,
      fixedConfig(),
      outputs: FakeOutputs()..gpuOk = true,
    );
    await rig.advance(settle);

    // Ready first, then delivered: the UI can show "applying" in between.
    for (final id in _all) {
      expect(
        rig.statuses.any(
          (s) =>
              s.devices[id]!.state == LightOutputState.ok &&
              s.devices[id]!.delivery == LightOutputDelivery.pending,
        ),
        isTrue,
        reason: '${id.name} was never ok and pending',
      );
    }
    expect(_allSent(rig.lastStatus), isTrue);
    rig.module.stop();
  });

  testWidgets('a config change makes the device pending until it is written', (
    tester,
  ) async {
    final rig = LightingEngineRig(
      tester,
      fixedConfig(),
      outputs: FakeOutputs()..gpuOk = true,
    );
    await rig.advance(settle);
    expect(_allSent(rig.lastStatus), isTrue);

    final held = Completer<bool>();
    rig.out.holdFans = held;
    rig.send(SetLightingConfig(fixedConfig().copyWith(brightness: .5)));
    await rig.advance(settle);
    // The new colors are in flight to the hub: not delivered yet.
    expect(
      deliveryOf(rig, LightDeviceId.alv2Group1),
      LightOutputDelivery.pending,
    );
    // The other families already wrote theirs.
    expect(deliveryOf(rig, LightDeviceId.chassis), LightOutputDelivery.sent);
    expect(deliveryOf(rig, LightDeviceId.ram1), LightOutputDelivery.sent);

    held.complete(true);
    await rig.advance(settle);
    expect(deliveryOf(rig, LightDeviceId.alv2Group1), LightOutputDelivery.sent);
    rig.module.stop();
  });

  testWidgets(
    'a frame composed under the old config does not mark the new one',
    (tester) async {
      final oldFrame = Completer<bool>();
      final rig = LightingEngineRig(
        tester,
        fixedConfig(),
        startNow: false,
        outputs: FakeOutputs()
          ..gpuOk = true
          ..holdFans = oldFrame,
      );
      rig.start();
      await rig.advance(settle);
      expect(
        deliveryOf(rig, LightDeviceId.alv2Group1),
        LightOutputDelivery.pending,
      );

      // The config changes while that first frame is still in flight.
      rig.send(SetLightingConfig(fixedConfig().copyWith(brightness: .5)));
      final newFrame = Completer<bool>();
      rig.out.holdFans = newFrame;
      oldFrame.complete(true);
      await rig.advance(settle);
      // The old frame was accepted, but it shows the old colors.
      expect(
        deliveryOf(rig, LightDeviceId.alv2Group1),
        LightOutputDelivery.pending,
      );

      newFrame.complete(true);
      await rig.advance(settle);
      expect(
        deliveryOf(rig, LightDeviceId.alv2Group1),
        LightOutputDelivery.sent,
      );
      rig.module.stop();
    },
  );

  testWidgets('identical output after a change ends as sent without a write', (
    tester,
  ) async {
    final rig = LightingEngineRig(
      tester,
      fixedConfig(),
      outputs: FakeOutputs()..gpuOk = true,
    );
    await rig.advance(settle);
    expect(_allSent(rig.lastStatus), isTrue);
    rig.out.clear();
    final before = rig.statuses.length;

    // Fixed devices ignore the effect, so every device keeps its colors.
    rig.send(SetLightingConfig(fixedConfig().copyWith(effectId: 'spectrum')));
    await rig.advance(settle);

    expect(rig.out.count('chassis'), 0);
    expect(rig.out.count('fanFrames'), 0);
    expect(rig.out.count('ram'), 0);
    expect(
      rig.statuses
          .skip(before)
          .any(
            (s) => s.devices.values.any((d) => d.delivery.name == 'pending'),
          ),
      isTrue,
      reason: 'the change showed as pending first',
    );
    expect(_allSent(rig.lastStatus), isTrue);
    rig.module.stop();
  });

  testWidgets('firmware effects are sent through the hardware applier', (
    tester,
  ) async {
    final rig = LightingEngineRig(
      tester,
      withModes(LightingConfig(), hardwareModes),
      outputs: FakeOutputs()..gpuOk = true,
    );
    await rig.advance(settle);
    for (final id in [
      LightDeviceId.alv2Group1,
      LightDeviceId.motherboard,
      LightDeviceId.gpu,
    ]) {
      expect(deliveryOf(rig, id), LightOutputDelivery.sent, reason: id.name);
    }
    expect(rig.out.count('fanHw'), greaterThan(0));

    // A different firmware speed for group 1 only.
    final config = rig.config;
    final next = config.copyWith(
      alv2Hardware: [
        for (final (i, hw) in config.alv2Hardware.indexed)
          i == 1 ? hw.copyWith(speed: hw.speed == 1 ? 3 : 1) : hw,
      ],
    );
    rig.send(SetLightingConfig(next));
    await rig.advance(const Duration(milliseconds: 50));
    expect(
      rig.statuses.last.devices[LightDeviceId.alv2Group1]!.delivery,
      anyOf(LightOutputDelivery.pending, LightOutputDelivery.sent),
    );
    await rig.advance(settle);
    expect(deliveryOf(rig, LightDeviceId.alv2Group1), LightOutputDelivery.sent);
    rig.module.stop();
  });

  testWidgets('a rejected hardware mode stays pending and unavailable', (
    tester,
  ) async {
    final rig = LightingEngineRig(
      tester,
      withModes(LightingConfig(), {
        LightDeviceId.alv2Group1: LightMode.hardware,
      }),
      startNow: false,
    );
    rig.out.fanHwOk = false;
    rig.start();
    await rig.advance(const Duration(seconds: 1));
    final down = rig.lastStatus.devices[LightDeviceId.alv2Group1]!;
    expect(down.state, LightOutputState.unavailable);
    expect(down.delivery, LightOutputDelivery.pending);

    rig.out.fanHwOk = true;
    await rig.advance(const Duration(seconds: 7));
    expect(deliveryOf(rig, LightDeviceId.alv2Group1), LightOutputDelivery.sent);
    rig.module.stop();
  });

  testWidgets('turning everything off is delivered, edits while off are not', (
    tester,
  ) async {
    final rig = LightingEngineRig(
      tester,
      fixedConfig(),
      outputs: FakeOutputs()..gpuOk = true,
    );
    await rig.advance(settle);

    rig.send(const SetArgbOff(true));
    await rig.advance(settle);
    expect(
      rig.lastStatus.devices[LightDeviceId.chassis]!.delivery,
      LightOutputDelivery.sent,
    );
    expect(_allSent(rig.lastStatus), isTrue);
    final count = rig.statuses.length;

    // Nothing is written while the lights are off, so nothing turns pending.
    rig.send(
      SetLightingConfig(fixedConfig().copyWith(argbOff: true, brightness: .3)),
    );
    await rig.advance(settle);
    expect(_allSent(rig.lastStatus), isTrue);
    expect(rig.statuses.length, count);

    // Turning them on again writes the colors again.
    rig.send(const SetArgbOff(false));
    await rig.advance(const Duration(seconds: 1));
    expect(_allSent(rig.lastStatus), isTrue);
    expect(
      rig.statuses
          .skip(count)
          .any(
            (s) => s.devices.values.any((d) => d.delivery.name == 'pending'),
          ),
      isTrue,
    );
    rig.module.stop();
  });

  testWidgets('a device that is down keeps its issue and recovers as pending', (
    tester,
  ) async {
    final rig = LightingEngineRig(
      tester,
      fixedConfig(),
      outputs: FakeOutputs()..gpuOk = true,
    );
    await rig.advance(settle);
    expect(deliveryOf(rig, LightDeviceId.chassis), LightOutputDelivery.sent);

    rig.out.boardOk = false;
    rig.send(SetLightingConfig(fixedConfig().copyWith(brightness: .5)));
    await rig.advance(settle);
    final down = rig.lastStatus.devices[LightDeviceId.chassis]!;
    expect(down.state, LightOutputState.unavailable);
    expect(down.issue, LightOutputIssue.ite);
    expect(down.delivery, LightOutputDelivery.pending);
    final downAt = rig.statuses.length;

    rig.out.boardOk = true;
    await rig.advance(const Duration(seconds: 7));
    final back = rig.statuses
        .skip(downAt)
        .where(
          (s) => s.devices[LightDeviceId.chassis]!.state == LightOutputState.ok,
        );
    expect(
      back.first.devices[LightDeviceId.chassis]!.delivery,
      LightOutputDelivery.pending,
    );
    expect(deliveryOf(rig, LightDeviceId.chassis), LightOutputDelivery.sent);
    rig.module.stop();
  });

  testWidgets('a Fury stick that failed is pending until it writes again', (
    tester,
  ) async {
    final rig = LightingEngineRig(
      tester,
      fixedConfig(),
      outputs: FakeOutputs()..gpuOk = true,
    );
    await rig.advance(settle);
    expect(deliveryOf(rig, LightDeviceId.ram1), LightOutputDelivery.sent);

    rig.out.ramOk = false;
    rig.send(SetLightingConfig(fixedConfig().copyWith(brightness: .5)));
    await rig.advance(settle);
    final down = rig.lastStatus.devices[LightDeviceId.ram1]!;
    expect(down.state, LightOutputState.unavailable);
    expect(down.delivery, LightOutputDelivery.pending);

    rig.out.ramOk = true;
    await rig.advance(const Duration(seconds: 7));
    expect(deliveryOf(rig, LightDeviceId.ram1), LightOutputDelivery.sent);
    rig.module.stop();
  });

  testWidgets('resume after suspend sends everything again', (tester) async {
    final rig = LightingEngineRig(
      tester,
      fixedConfig(),
      outputs: FakeOutputs()..gpuOk = true,
    );
    await rig.advance(settle);
    expect(_allSent(rig.lastStatus), isTrue);
    final count = rig.statuses.length;

    await rig.fire(rig.watcher.beforeSleep);
    rig.watcher.afterResume!();
    await rig.advance(const Duration(seconds: 1));

    final after = rig.statuses.skip(count).toList();
    expect(
      after.any(
        (s) => s.devices.values.any(
          (d) =>
              d.state == LightOutputState.ok &&
              d.delivery == LightOutputDelivery.pending,
        ),
      ),
      isTrue,
      reason: 'the re-init showed the devices as pending',
    );
    expect(_allSent(rig.lastStatus), isTrue);
    rig.module.stop();
  });

  testWidgets('an animated effect does not flap the status per frame', (
    tester,
  ) async {
    final rig = LightingEngineRig(
      tester,
      LightingConfig(),
      outputs: FakeOutputs()..gpuOk = true,
    );
    await rig.advance(settle);
    expect(_allSent(rig.lastStatus), isTrue);
    final settled = rig.statuses.length;
    rig.out.clear();

    await rig.advance(const Duration(seconds: 8));

    // Frames keep going out...
    expect(rig.out.count('chassis'), greaterThan(100));
    // ...but the device map never changes again: only fps and loops do, at
    // most once a second.
    final later = rig.statuses.skip(settled - 1).toList();
    for (var i = 1; i < later.length; i++) {
      expect(mapEquals(later[i].devices, later[i - 1].devices), isTrue);
    }
    expect(later.length - 1, lessThanOrEqualTo(9));
    rig.module.stop();
  });
}
