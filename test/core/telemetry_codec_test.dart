import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/backend/codecs/fans_telemetry_codec.dart';
import 'package:lumivent/core/backend/codecs/lighting_telemetry_codec.dart';
import 'package:lumivent/core/backend/codecs/nvme_health_codec.dart';
import 'package:lumivent/core/backend/fan_group_telemetry.dart';
import 'package:lumivent/core/backend/fans_telemetry.dart';
import 'package:lumivent/core/backend/lighting_telemetry.dart';
import 'package:lumivent/core/backend/nvme_fault.dart';
import 'package:lumivent/core/backend/nvme_health.dart';
import 'package:lumivent/core/backend/nvme_inventory.dart';
import 'package:lumivent/core/backend/nvme_smart_data.dart';
import 'package:lumivent/core/backend/rgb_device_status.dart';
import 'package:lumivent/core/backend/rgb_loop_stats.dart';
import 'package:lumivent/core/backend/rgb_output_family.dart';

void main() {
  group('fans telemetry', () {
    test('round-trips groups, hub flags, and failsafe', () {
      const fans = FansTelemetry(
        hubOk: true,
        syncOff: true,
        groups: [
          FanGroupTelemetry(
            group: 1,
            temperature: 55.5,
            rawTemperature: 56,
            targetRpm: 1200,
            duty: 70,
            failsafe: true,
          ),
          FanGroupTelemetry(group: 2),
        ],
      );
      final decoded = decodeFansTelemetry(encodeFansTelemetry(fans))!;
      expect(decoded.hubOk, isTrue);
      expect(decoded.syncOff, isTrue);
      final first = decoded.groups[0];
      expect(first.group, 1);
      expect(first.temperature, 55.5);
      expect(first.rawTemperature, 56);
      expect(first.targetRpm, 1200);
      expect(first.duty, 70);
      expect(first.failsafe, isTrue);
    });

    test('unavailable values have no key and decode as null, not zero', () {
      final encoded = encodeFanGroupTelemetry(
        const FanGroupTelemetry(group: 3),
      );
      expect(
        encoded.keys,
        unorderedEquals(['group', 'failsafe']),
        reason: 'no temperature, rpm, or duty keys',
      );
      final decoded = decodeFanGroupTelemetry(encoded)!;
      expect(decoded.temperature, isNull);
      expect(decoded.rawTemperature, isNull);
      expect(decoded.targetRpm, isNull);
      expect(decoded.duty, isNull);
      expect(decoded.failsafe, isFalse);
    });

    test('a malformed group is rejected', () {
      for (final bad in <Map<String, Object?>>[
        {'group': '1'},
        {'group': -1},
        {'group': 1, 'temperature': double.nan},
        {'group': 1, 'temperature': 'hot'},
        {'group': 1, 'rawTemperature': double.infinity},
        {'group': 1, 'targetRpm': 12.5},
        {'group': 1, 'targetRpm': -5},
        {'group': 1, 'duty': 101},
        {'group': 1, 'duty': '70'},
        {'group': 1, 'failsafe': 1},
        {'temperature': 50},
      ]) {
        expect(decodeFanGroupTelemetry(bad), isNull, reason: '$bad');
      }
      expect(decodeFanGroupTelemetry('x'), isNull);
    });

    test('bad groups are dropped and the rest are kept', () {
      final decoded = decodeFansTelemetry({
        'hubOk': true,
        'groups': [
          {'group': 1},
          {'group': 'x'},
          7,
          {'group': 2, 'duty': 50},
        ],
      })!;
      expect(decoded.groups.map((g) => g.group), [1, 2]);
      expect(decoded.syncOff, isFalse);
    });

    test('a status without hubOk or groups is rejected', () {
      expect(decodeFansTelemetry({'groups': []}), isNull);
      expect(decodeFansTelemetry({'hubOk': 1, 'groups': []}), isNull);
      expect(decodeFansTelemetry({'hubOk': true}), isNull);
      expect(
        decodeFansTelemetry({'hubOk': true, 'syncOff': 'y', 'groups': []}),
        isNull,
      );
      expect(decodeFansTelemetry(null), isNull);
    });
  });

  group('lighting telemetry', () {
    test('round-trips devices with issue and args, and loops', () {
      const lighting = LightingTelemetry(
        fps: 29.5,
        devices: [
          RgbDeviceStatus(device: 'gpu', state: RgbOutputState.ok),
          RgbDeviceStatus(
            device: 'ram1',
            state: RgbOutputState.unavailable,
            issue: RgbOutputIssue.blocked,
            args: ['guard'],
          ),
        ],
        loops: [
          RgbLoopStats(family: RgbOutputFamily.gpu, fps: 8, sendMs: 4.5),
          RgbLoopStats(family: RgbOutputFamily.ite, fps: 0),
        ],
      );
      final decoded = decodeLightingTelemetry(
        encodeLightingTelemetry(lighting),
      )!;
      expect(decoded.fps, 29.5);
      expect(decoded.devices[0].device, 'gpu');
      expect(decoded.devices[0].issue, isNull);
      expect(decoded.devices[0].args, isEmpty);
      expect(decoded.devices[1].state, RgbOutputState.unavailable);
      expect(decoded.devices[1].issue, RgbOutputIssue.blocked);
      expect(decoded.devices[1].args, ['guard']);
      expect(decoded.loops[0].family, RgbOutputFamily.gpu);
      expect(decoded.loops[0].sendMs, 4.5);
      expect(decoded.loops[1].sendMs, isNull);
    });

    test('every enum round-trips by its stable name', () {
      for (final state in RgbOutputState.values) {
        for (final issue in RgbOutputIssue.values) {
          final decoded = decodeRgbDeviceStatus(
            encodeRgbDeviceStatus(
              RgbDeviceStatus(device: 'gpu', state: state, issue: issue),
            ),
          )!;
          expect(decoded.state, state);
          expect(decoded.issue, issue);
        }
      }
      for (final family in RgbOutputFamily.values) {
        expect(
          decodeRgbLoopStats(
            encodeRgbLoopStats(RgbLoopStats(family: family, fps: 1)),
          )!.family,
          family,
        );
      }
    });

    test('delivery round-trips and a missing one is pending, never sent', () {
      for (final delivery in RgbDelivery.values) {
        final decoded = decodeRgbDeviceStatus(
          encodeRgbDeviceStatus(
            RgbDeviceStatus(
              device: 'gpu',
              state: RgbOutputState.ok,
              delivery: delivery,
            ),
          ),
        )!;
        expect(decoded.delivery, delivery);
      }
      for (final raw in <Object?>[
        {'device': 'gpu', 'state': 'ok'},
        {'device': 'gpu', 'state': 'ok', 'delivery': null},
      ]) {
        expect(decodeRgbDeviceStatus(raw)!.delivery, RgbDelivery.pending);
      }
      // A default constructor never claims delivery either.
      expect(
        const RgbDeviceStatus(device: 'gpu', state: RgbOutputState.ok).delivery,
        RgbDelivery.pending,
      );
    });

    test('an unknown or mistyped delivery rejects the device', () {
      for (final delivery in <Object?>['confirmed', 'SENT', 1, true, []]) {
        expect(
          decodeRgbDeviceStatus({
            'device': 'gpu',
            'state': 'ok',
            'delivery': delivery,
          }),
          isNull,
          reason: '$delivery',
        );
      }
    });

    test('a malformed device is rejected', () {
      for (final bad in <Object?>[
        {'device': 'gpu', 'state': 'broken'},
        {'device': 'gpu'},
        {'device': '', 'state': 'ok'},
        {'state': 'ok'},
        {'device': 'gpu', 'state': 'ok', 'issue': 'mystery'},
        {'device': 'gpu', 'state': 'ok', 'issue': 3},
        {'device': 'gpu', 'state': 'ok', 'args': 'x'},
        {
          'device': 'gpu',
          'state': 'ok',
          'args': ['a', 1],
        },
        'gpu',
      ]) {
        expect(decodeRgbDeviceStatus(bad), isNull, reason: '$bad');
      }
    });

    test('a malformed loop is rejected', () {
      for (final bad in <Object?>[
        {'family': 'usb', 'fps': 1},
        {'family': 'gpu'},
        {'family': 'gpu', 'fps': double.nan},
        {'family': 'gpu', 'fps': -1},
        {'family': 'gpu', 'fps': 1, 'sendMs': 'slow'},
        {'family': 'gpu', 'fps': 1, 'sendMs': -2},
      ]) {
        expect(decodeRgbLoopStats(bad), isNull, reason: '$bad');
      }
    });

    test('bad entries are dropped; a bad fps rejects the status', () {
      final decoded = decodeLightingTelemetry({
        'fps': 30,
        'devices': [
          {'device': 'gpu', 'state': 'ok'},
          {'device': 'gpu', 'state': 'nope'},
        ],
        'loops': [
          {'family': 'x', 'fps': 1},
        ],
      })!;
      expect(decoded.devices, hasLength(1));
      expect(decoded.loops, isEmpty);
      expect(decodeLightingTelemetry({'devices': []}), isNull);
      expect(decodeLightingTelemetry({'fps': -1, 'devices': []}), isNull);
      expect(
        decodeLightingTelemetry({'fps': double.infinity, 'devices': []}),
        isNull,
      );
      expect(decodeLightingTelemetry({'fps': 1}), isNull);
      expect(
        decodeLightingTelemetry({'fps': 1, 'devices': [], 'loops': 3}),
        isNull,
      );
    });
  });

  group('nvme health', () {
    const smart = NvmeSmartData(
      criticalWarning: 0,
      compositeKelvin: 311,
      availableSpare: 100,
      availableSpareThreshold: 10,
      percentageUsed: 4,
      dataUnitsRead: 1,
      dataUnitsWritten: 2,
      hostReadCommands: 3,
      hostWriteCommands: 4,
      controllerBusyMinutes: 5,
      powerCycles: 6,
      powerOnHours: 7,
      unsafeShutdowns: 8,
      mediaErrors: 9,
      errorLogEntries: 10,
      warningTempMinutes: 11,
      criticalTempMinutes: 12,
      sensorsKelvin: [311, 0, 0],
    );
    final at = DateTime.utc(2026, 12, 10, 12);

    Map<String, Object?> identity() => {
      'controller': 'nvme0',
      'model': 'M',
      'serial': 'S',
      'firmware': 'F',
    };

    test('round-trips an SSD with SMART data', () {
      final decoded = decodeNvmeHealth(
        encodeNvmeHealth(
          const NvmeHealth(
            controller: 'nvme0',
            model: 'M',
            serial: 'S',
            firmware: 'F',
            capacityBytes: 1000,
            smart: smart,
          ),
        ),
      )!;
      expect(decoded.controller, 'nvme0');
      expect(decoded.capacityBytes, 1000);
      expect(decoded.fault, isNull);
      expect(decoded.smart!.compositeKelvin, 311);
      expect(decoded.smart!.criticalTempMinutes, 12);
      expect(decoded.smart!.sensorsKelvin, [311, 0, 0]);
    });

    test('round-trips an SSD with a fault and every fault kind', () {
      for (final kind in NvmeFaultKind.values) {
        final decoded = decodeNvmeHealth(
          encodeNvmeHealth(
            NvmeHealth(
              controller: 'nvme0',
              model: 'M',
              serial: 'S',
              firmware: 'F',
              fault: NvmeFault(kind, message: 'm', exitCode: 3, stderr: 'e'),
            ),
          ),
        )!;
        expect(decoded.smart, isNull);
        expect(decoded.fault!.kind, kind);
        expect(decoded.fault!.message, 'm');
        expect(decoded.fault!.exitCode, 3);
        expect(decoded.fault!.stderr, 'e');
        expect(decoded.capacityBytes, isNull);
      }
    });

    test('an SSD with an incomplete or malformed SMART log is rejected', () {
      final good = encodeNvmeSmartData(smart);
      expect(decodeNvmeSmartData(good), isNotNull);
      final cases = <Map<String, Object?>>[
        {...good}..remove('powerOnHours'),
        {...good, 'powerOnHours': '7'},
        {...good, 'powerOnHours': 7.5},
        {...good, 'powerOnHours': -1},
        {...good, 'compositeKelvin': double.nan},
        {...good, 'sensorsKelvin': 'x'},
        {
          ...good,
          'sensorsKelvin': [311, 'x'],
        },
        {...good}..remove('sensorsKelvin'),
      ];
      for (final bad in cases) {
        expect(decodeNvmeSmartData(bad), isNull, reason: '$bad');
        expect(
          decodeNvmeHealth({...identity(), 'smart': bad}),
          isNull,
          reason: 'the SSD is dropped, not shown as healthy',
        );
      }
    });

    test('malformed identity, capacity, or fault is rejected', () {
      for (final bad in <Map<String, Object?>>[
        {...identity()}..remove('serial'),
        {...identity(), 'controller': ''},
        {...identity(), 'model': 1},
        {...identity(), 'capacityBytes': -1},
        {...identity(), 'capacityBytes': 'big'},
        {
          ...identity(),
          'fault': {'kind': 'exploded'},
        },
        {
          ...identity(),
          'fault': {'kind': 'device', 'exitCode': 'x'},
        },
      ]) {
        expect(decodeNvmeHealth(bad), isNull, reason: '$bad');
      }
      expect(decodeNvmeHealth(7), isNull);
    });

    test('the inventory drops bad SSDs and needs a timestamp', () {
      final decoded = decodeNvmeInventory(
        encodeNvmeInventory(
          NvmeInventory(
            readAt: at,
            ssds: const [
              NvmeHealth(
                controller: 'nvme0',
                model: 'M',
                serial: 'S',
                firmware: 'F',
              ),
            ],
          ),
        ),
      )!;
      expect(decoded.readAt, at);
      expect(decoded.ssds.single.controller, 'nvme0');

      final partial = decodeNvmeInventory({
        'at': at.toIso8601String(),
        'ssds': [
          identity(),
          {'controller': 'nvme1'},
        ],
      })!;
      expect(partial.ssds.map((s) => s.controller), ['nvme0']);
      expect(decodeNvmeInventory({'ssds': []}), isNull);
      expect(decodeNvmeInventory({'at': 'soon', 'ssds': []}), isNull);
      expect(decodeNvmeInventory({'at': at.toIso8601String()}), isNull);
    });
  });
}
