import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/lighting_mapping.dart';
import 'package:lumivent/core/backend/lighting_telemetry.dart';
import 'package:lumivent/core/backend/rgb_device_status.dart';
import 'package:lumivent/core/backend/rgb_loop_stats.dart';
import 'package:lumivent/core/backend/rgb_output_family.dart';
import 'package:lumivent/features/lighting/lighting.dart';

void main() {
  group('enums', () {
    test('output states round-trip and match by name', () {
      for (final state in LightOutputState.values) {
        expect(lightOutputStateOf(rgbOutputStateOf(state)), state);
      }
      for (final state in RgbOutputState.values) {
        expect(rgbOutputStateOf(lightOutputStateOf(state)), state);
      }
      expect(
        LightOutputState.values.map((e) => e.name),
        RgbOutputState.values.map((e) => e.name),
      );
    });

    test('deliveries round-trip and match by name', () {
      for (final delivery in LightOutputDelivery.values) {
        expect(lightOutputDeliveryOf(rgbDeliveryOf(delivery)), delivery);
      }
      for (final delivery in RgbDelivery.values) {
        expect(rgbDeliveryOf(lightOutputDeliveryOf(delivery)), delivery);
      }
      expect(
        LightOutputDelivery.values.map((e) => e.name),
        RgbDelivery.values.map((e) => e.name),
      );
    });

    test('output issues round-trip and match by name', () {
      for (final issue in LightOutputIssue.values) {
        expect(lightOutputIssueOf(rgbOutputIssueOf(issue)), issue);
      }
      for (final issue in RgbOutputIssue.values) {
        expect(rgbOutputIssueOf(lightOutputIssueOf(issue)), issue);
      }
      expect(
        LightOutputIssue.values.map((e) => e.name),
        RgbOutputIssue.values.map((e) => e.name),
      );
    });

    test('output families round-trip and match by name', () {
      for (final family in OutputFamily.values) {
        expect(outputFamilyOf(rgbOutputFamilyOf(family)), family);
      }
      for (final family in RgbOutputFamily.values) {
        expect(rgbOutputFamilyOf(outputFamilyOf(family)), family);
      }
      expect(
        OutputFamily.values.map((e) => e.name),
        RgbOutputFamily.values.map((e) => e.name),
      );
    });
  });

  test('telemetry becomes a LightingStatus field by field', () {
    final status = lightingStatusFrom(
      const LightingTelemetry(
        fps: 28,
        devices: [
          RgbDeviceStatus(device: 'gpu', state: RgbOutputState.ok),
          RgbDeviceStatus(
            device: 'ram1',
            state: RgbOutputState.unavailable,
            issue: RgbOutputIssue.ram,
            args: ['detail'],
          ),
          RgbDeviceStatus(device: 'unknownDevice', state: RgbOutputState.ok),
        ],
        loops: [RgbLoopStats(family: RgbOutputFamily.fans, fps: 9, sendMs: 2)],
      ),
    );
    expect(status.fps, 28);
    expect(status.devices.keys, {LightDeviceId.gpu, LightDeviceId.ram1});
    expect(status.devices[LightDeviceId.gpu]!.state, LightOutputState.ok);
    expect(status.devices[LightDeviceId.gpu]!.issue, isNull);
    final ram = status.devices[LightDeviceId.ram1]!;
    expect(ram.state, LightOutputState.unavailable);
    expect(ram.issue, LightOutputIssue.ram);
    expect(ram.args, ['detail']);
    expect(status.loops[OutputFamily.fans], const LoopStats(fps: 9, sendMs: 2));
  });

  test('delivery crosses the mapping both ways; missing stays pending', () {
    final status = lightingStatusFrom(
      const LightingTelemetry(
        fps: 1,
        devices: [
          RgbDeviceStatus(
            device: 'gpu',
            state: RgbOutputState.ok,
            delivery: RgbDelivery.sent,
          ),
          RgbDeviceStatus(device: 'ram1', state: RgbOutputState.ok),
        ],
      ),
    );
    expect(
      status.devices[LightDeviceId.gpu]!.delivery,
      LightOutputDelivery.sent,
    );
    expect(
      status.devices[LightDeviceId.ram1]!.delivery,
      LightOutputDelivery.pending,
    );
    final back = lightingTelemetryOf(status);
    expect(
      back.devices.map((d) => (d.device, d.delivery)),
      containsAll([('gpu', RgbDelivery.sent), ('ram1', RgbDelivery.pending)]),
    );
  });

  test('a LightingStatus survives the trip through the transport model', () {
    final original = LightingStatus(
      {
        for (final id in LightDeviceId.values)
          id: LightOutputStatus(
            id == LightDeviceId.gpu
                ? LightOutputState.ok
                : LightOutputState.unavailable,
            issue: id == LightDeviceId.gpu ? null : LightOutputIssue.blocked,
            args: id == LightDeviceId.gpu ? const [] : const ['why'],
            delivery: id == LightDeviceId.gpu
                ? LightOutputDelivery.sent
                : LightOutputDelivery.pending,
          ),
      },
      fps: 12,
      loops: {
        for (final family in OutputFamily.values)
          family: const LoopStats(fps: 3, sendMs: null),
      },
    );
    final back = lightingStatusFrom(lightingTelemetryOf(original));
    expect(back.fps, 12);
    expect(back.devices, original.devices);
    expect(back.loops, original.loops);
  });
}
