import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/devices/devices_infrastructure.dart'
    show furyBusName;
import 'package:lumivent/features/system/domain/diagnostics/diagnostics.dart';
import 'package:lumivent/features/system/domain/diagnostics/board_sensors_data.dart';
import 'package:lumivent/features/system/domain/diagnostics/nvme_helper_data.dart';
import 'package:lumivent/features/system/infrastructure/linux_diagnostics.dart';

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('lumivent-sys-'));
  tearDown(() => root.deleteSync(recursive: true));

  void write(String path, String content) => (File(
    '${root.path}/$path',
  )..createSync(recursive: true)).writeAsStringSync(content);

  test('diagnostics with everything installed and nothing installed', () async {
    expect(
      (await runDiagnostics(
        sysfsRoot: root.path,
        etcRoot: root.path,
        usrRoot: '${root.path}/usr',
        nvmeHelper: () => nvmeHelperCheck(),
      )).map((c) => c.state),
      [
        CheckState.warn,
        CheckState.warn,
        CheckState.warn,
        CheckState.warn,
        CheckState.warn,
      ],
    );
    // The package installs the rule under /usr/lib/udev/rules.d.
    write('usr/lib/udev/rules.d/99-lumivent.rules', '');
    write('class/hwmon/hwmon3/name', 'it8689\n');
    write('class/hwmon/hwmon4/name', 'it8792\n');
    write('class/hwmon/hwmon5/name', 'spd5118\n');
    write('class/i2c-dev/i2c-10/name', furyBusName);
    final checks = await runDiagnostics(
      sysfsRoot: root.path,
      etcRoot: root.path,
      usrRoot: '${root.path}/usr',
      nvmeHelper: () => nvmeHelperCheck(
        helper: '/usr/lib/lumivent/lumivent-nvme-smart',
        getcap: (p) async => '$p cap_dac_read_search,cap_sys_admin=ep\n',
      ),
    );
    expect(checks.map((c) => c.state), everyElement(CheckState.ok));
    expect((checks[1].data as BoardSensorsData).modules, ['it8689', 'it8792']);
  });

  test('udev rules are also found in the legacy /etc location', () {
    write('udev/rules.d/99-lumivent.rules', '');
    return expectLater(
      udevRulesInstalled(etcRoot: root.path, usrRoot: root.path),
      completion(isTrue),
    );
  });

  test('NVMe helper without capabilities is a warning', () async {
    final c = await nvmeHelperCheck(
      helper: '/x/lumivent-nvme-smart',
      getcap: (_) async => '',
    );
    expect(c.state, CheckState.warn);
    final data = c.data as NvmeHelperData;
    expect(data.path, '/x/lumivent-nvme-smart');
    expect(data.hasCaps, isFalse);
  });

  test('a getcap that does not answer is not reported as no caps', () async {
    final c = await nvmeHelperCheck(
      helper: '/x/lumivent-nvme-smart',
      getcap: (_) => Completer<String>().future,
      timeout: const Duration(milliseconds: 20),
    );
    expect(c.state, CheckState.pending);
  });

  test('a hwmon entry that vanishes before the read is skipped', () async {
    write('class/hwmon/hwmon1/name', 'gone');
    write('class/hwmon/hwmon2/name', 'it8689\n');

    final names = await hwmonNames(
      sysfsRoot: root.path,
      read: (file) => file.path.contains('hwmon1')
          ? Future.error(PathNotFoundException(file.path, const OSError()))
          : file.readAsString(),
    );

    expect(names, {'it8689'});
  });
}
