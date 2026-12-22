import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/lumivent_colors.dart';
import 'package:lumivent/core/ui/status_tone.dart';
import 'package:lumivent/core/ui/status_dot.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:material_ui/material_ui.dart';

DeviceSnapshot _snapshot(DeviceStatus status) => DeviceSnapshot(
  devices: [
    DeviceInfo(
      id: 'gpu',
      kind: DeviceKind.gpu,
      label: DeviceLabel.graphicsCard,
      model: 'GPU',
      status: status,
    ),
  ],
  conflicts: const [],
  scannedAt: DateTime(2026),
);

void main() {
  const colors = LumiventColors.dark;

  Future<Color> dotColor(
    WidgetTester tester,
    DeviceStatus status, {
    Set<String> lost = const {},
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.dark),
        home: Scaffold(
          body: AppStringsScope(
            strings: AppStrings.en,
            child: DeviceSummary(
              snapshot: _snapshot(status),
              lostDevices: lost,
            ),
          ),
        ),
      ),
    );
    // A device that is fine shows a dot; anything else shows the tone's icon.
    if (find.byType(StatusDot).evaluate().isNotEmpty) {
      return tester.widget<StatusDot>(find.byType(StatusDot)).color;
    }
    return tester.widget<Icon>(find.byType(Icon)).color!;
  }

  testWidgets('a device never found is muted, a lost one is a warning', (
    tester,
  ) async {
    expect(await dotColor(tester, DeviceStatus.missing), colors.muted);
    expect(
      await dotColor(tester, DeviceStatus.missing, lost: {'gpu'}),
      colors.warn,
    );
    expect(await dotColor(tester, DeviceStatus.ok), colors.ok);
  });

  test('status labels tell disconnected from not found', () {
    final en = AppStrings.en;
    expect(DeviceStatus.missing.label(en), 'Not found');
    expect(DeviceStatus.missing.label(en, lost: true), 'Disconnected');
    expect(DeviceStatus.ok.label(en, lost: true), 'Connected');
    expect(
      DeviceStatus.missing.label(AppStrings.pt, lost: true),
      'Desconectado',
    );
    expect(DeviceStatus.missing.color(colors, lost: true), colors.warn);
    expect(DeviceStatus.missing.color(colors), colors.muted);
    expect(DeviceStatus.missing.tone(lost: true), StatusTone.disconnected);
    expect(DeviceStatus.missing.tone(), StatusTone.neutral);
    expect(DeviceStatus.ok.tone(lost: true), StatusTone.ok);
    expect(DeviceStatus.error.tone(), StatusTone.danger);
    expect(DeviceStatus.blocked.tone(), StatusTone.warn);
  });

  testWidgets('a problem is not told by color alone', (tester) async {
    final semantics = tester.ensureSemantics();
    await dotColor(tester, DeviceStatus.noPermission);
    expect(find.byIcon(StatusTone.warn.icon), findsOneWidget);
    expect(find.bySemanticsLabel('GPU: No permission'), findsOneWidget);

    await dotColor(tester, DeviceStatus.ok);
    expect(find.byType(Icon), findsNothing);
    expect(find.bySemanticsLabel('GPU: Connected'), findsOneWidget);
    semantics.dispose();
  });
}
