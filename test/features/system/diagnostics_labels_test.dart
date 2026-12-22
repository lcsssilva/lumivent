import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/system/application/hub_argb_sync_data.dart';
import 'package:lumivent/features/system/domain/diagnostics/board_sensors_data.dart';
import 'package:lumivent/features/system/domain/diagnostics/diagnostic_check.dart';
import 'package:lumivent/features/system/domain/diagnostics/diagnostics.dart';
import 'package:lumivent/features/system/domain/diagnostics/lighting_loop_data.dart';
import 'package:lumivent/features/system/domain/diagnostics/loop_sample.dart';
import 'package:lumivent/features/system/domain/diagnostics/memory_smbus_data.dart';
import 'package:lumivent/features/system/domain/diagnostics/memory_temperature_data.dart';
import 'package:lumivent/features/system/domain/diagnostics/nvme_helper_data.dart';
import 'package:lumivent/features/system/domain/diagnostics/udev_rules_data.dart';
import 'package:lumivent/features/system/presentation/diagnostics_labels.dart';

void main() {
  final en = AppStrings.en;
  final pt = AppStrings.pt;

  test('every diagnostic id has a catalog label', () {
    expect(
      diagnosticLabel(DiagnosticId.udevRules, en.system),
      en.system.udevRules,
    );
    expect(
      diagnosticLabel(DiagnosticId.boardSensors, en.system),
      en.system.boardSensors,
    );
    expect(
      diagnosticLabel(DiagnosticId.memorySmbus, en.system),
      en.system.memorySmbus,
    );
    expect(
      diagnosticLabel(DiagnosticId.memoryTemperature, en.system),
      en.system.memoryTemperature,
    );
    expect(
      diagnosticLabel(DiagnosticId.nvmeHelper, en.system),
      en.system.nvmeSmartHelper,
    );
    expect(
      diagnosticLabel(DiagnosticId.hubRpmSync, en.system),
      en.system.hubRpmSync,
    );
    expect(
      diagnosticLabel(DiagnosticId.hubArgbSync, en.system),
      en.system.hubArgbSync,
    );
    expect(
      diagnosticLabel(DiagnosticId.lightingLoop, en.system),
      en.system.lightingLoop,
    );
    expect(
      diagnosticLabel(DiagnosticId.udevRules, pt.system),
      pt.system.udevRules,
    );
  });

  test('static environment checks translate their typed data', () {
    expect(
      diagnosticDetail(
        const DiagnosticCheck(
          DiagnosticId.udevRules,
          CheckState.warn,
          UdevRulesData(installed: false),
        ),
        en,
      ),
      en.system.udevMissing(udevRulesFileName),
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(
          DiagnosticId.boardSensors,
          CheckState.ok,
          BoardSensorsData(['it8689', 'it8792']),
        ),
        en,
      ),
      en.system.boardSensorsLoaded('it8689 + it8792'),
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(
          DiagnosticId.memorySmbus,
          CheckState.ok,
          MemorySmbusData(bus: 'i2c-10'),
        ),
        en,
      ),
      en.system.memorySmbusOk('i2c-10'),
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(DiagnosticId.memorySmbus, CheckState.warn),
        en,
      ),
      en.system.memorySmbusMissing,
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(
          DiagnosticId.memoryTemperature,
          CheckState.ok,
          MemoryTemperatureData(driver: 'spd5118'),
        ),
        en,
      ),
      en.system.memoryTemperatureOk('spd5118'),
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(DiagnosticId.memoryTemperature, CheckState.warn),
        en,
      ),
      en.system.memoryTemperatureMissing,
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(
          DiagnosticId.nvmeHelper,
          CheckState.warn,
          NvmeHelperData(path: '/x/helper', hasCaps: false),
        ),
        en,
      ),
      en.system.nvmeHelperNoCaps('/x/helper'),
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(DiagnosticId.nvmeHelper, CheckState.warn),
        en,
      ),
      en.system.nvmeHelperMissing,
    );
  });

  test('hub checks follow their state and output issue', () {
    expect(
      diagnosticDetail(
        const DiagnosticCheck(DiagnosticId.hubRpmSync, CheckState.pending),
        en,
      ),
      en.system.hubRpmSyncPending,
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(DiagnosticId.hubRpmSync, CheckState.ok),
        en,
      ),
      en.system.hubRpmSyncOk,
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(DiagnosticId.hubRpmSync, CheckState.warn),
        en,
      ),
      en.system.hubRpmSyncWarn,
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(DiagnosticId.hubArgbSync, CheckState.pending),
        en,
      ),
      en.system.hubArgbSyncPending,
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(DiagnosticId.hubArgbSync, CheckState.ok),
        en,
      ),
      en.system.hubArgbSyncOk,
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(
          DiagnosticId.hubArgbSync,
          CheckState.warn,
          HubArgbSyncData(
            LightOutputStatus(
              LightOutputState.unavailable,
              issue: LightOutputIssue.hub,
            ),
          ),
        ),
        en,
      ),
      outputIssueLabel(en, LightOutputIssue.hub, const []),
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(
          DiagnosticId.hubArgbSync,
          CheckState.warn,
          HubArgbSyncData(null),
        ),
        en,
      ),
      en.system.hubUnavailable,
    );
  });

  test('lighting loop joins every family and handles missing values', () {
    expect(
      diagnosticDetail(
        const DiagnosticCheck(
          DiagnosticId.lightingLoop,
          CheckState.ok,
          LightingLoopData([
            LoopSample(LoopFamily.fans, fps: 30, sendMs: 1.25),
            LoopSample(LoopFamily.board),
            LoopSample(LoopFamily.gpu, fps: 0),
          ]),
        ),
        en,
      ),
      'fans 30.0 fps, 1.3 ms · board/case — · GPU 0.0 fps',
    );
    expect(
      diagnosticDetail(
        const DiagnosticCheck(DiagnosticId.lightingLoop, CheckState.ok),
        en,
      ),
      '',
    );
  });
}
