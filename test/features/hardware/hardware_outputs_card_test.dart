import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_output_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_outputs_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/widgets/hardware_outputs_card.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  HardwareOutputsUiState outputs, {
  AppStrings strings = AppStrings.pt,
}) async {
  await tester.pumpWidget(
    AppStringsScope(
      strings: strings,
      child: MaterialApp(
        theme: buildTheme(Brightness.dark),
        home: Scaffold(body: HardwareOutputsCard(outputs)),
      ),
    ),
  );
}

void main() {
  final pt = AppStrings.pt;

  testWidgets('before the engine reports, it waits', (tester) async {
    await _pump(tester, const HardwareOutputsUiState());

    expect(find.text(pt.hardware.lightingOutputs), findsOneWidget);
    expect(find.text(pt.hardware.waitingOutputStatus), findsOneWidget);
  });

  testWidgets('a working output shows its device and available pill', (
    tester,
  ) async {
    await _pump(
      tester,
      const HardwareOutputsUiState(
        known: true,
        outputs: [
          HardwareOutputUiState(
            device: LightDeviceId.gpu,
            state: LightOutputState.ok,
          ),
        ],
      ),
    );

    expect(find.text(deviceLabel(pt, LightDeviceId.gpu)), findsOneWidget);
    expect(find.text(pt.hardware.outputAvailable), findsOneWidget);
    expect(find.text(pt.lighting.outputHub), findsNothing);
  });

  testWidgets('an unavailable output shows its issue and technical args', (
    tester,
  ) async {
    await _pump(
      tester,
      const HardwareOutputsUiState(
        known: true,
        outputs: [
          HardwareOutputUiState(
            device: LightDeviceId.alv2Group1,
            state: LightOutputState.unavailable,
            issue: LightOutputIssue.blocked,
            args: ['simulated command failure'],
          ),
        ],
      ),
    );

    expect(find.text(pt.hardware.outputUnavailable), findsOneWidget);
    expect(
      find.text(
        outputIssueLabel(pt, LightOutputIssue.blocked, const [
          'simulated command failure',
        ]),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an unsupported output has its own pill and issue', (
    tester,
  ) async {
    await _pump(
      tester,
      const HardwareOutputsUiState(
        known: true,
        outputs: [
          HardwareOutputUiState(
            device: LightDeviceId.gpu,
            state: LightOutputState.unsupported,
            issue: LightOutputIssue.unsupported,
          ),
        ],
      ),
    );

    expect(find.text(pt.hardware.outputUnsupported), findsOneWidget);
    expect(find.text(pt.lighting.outputUnsupported), findsOneWidget);
  });

  testWidgets('English smoke test', (tester) async {
    await _pump(tester, const HardwareOutputsUiState(), strings: AppStrings.en);

    expect(find.text('Lighting output'), findsOneWidget);
    expect(find.text('Waiting for the output status…'), findsOneWidget);
  });
}
