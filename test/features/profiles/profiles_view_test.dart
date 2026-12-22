import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/profiles.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';
import 'profiles_rig.dart';

Profile _profile(String name, {double brightness = 1, String? id}) => Profile(
  id: id ?? name.toLowerCase().replaceAll(' ', '-'),
  name: name,
  savedAt: DateTime(2026, 12, 20, 9, 5),
  fans: FansConfig.defaults(),
  lighting: LightingConfig(brightness: brightness),
);

void main() {
  final pt = AppStrings.pt.profiles;
  late ProfilesRig rig;

  Future<void> pump(
    WidgetTester tester, {
    List<Profile> saved = const [],
    AppStrings? strings,
    Size size = const Size(900, 700),
  }) async {
    rig = profilesRig(saved);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final view = MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: const Scaffold(body: ProfilesView()),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: rig.container,
        child: strings == null
            ? withPortuguese(view)
            : AppStringsScope(strings: strings, child: view),
      ),
    );
    await tester.pump();
  }

  List<String> names() => [
    for (final p in rig.container.read(profilesProvider)) p.name,
  ];

  testWidgets('English smoke test: empty state explains how to save', (
    tester,
  ) async {
    await pump(tester, strings: AppStrings.en);

    expect(find.text('Saved profiles'), findsOneWidget);
    expect(find.text('0 of 20 profiles'), findsOneWidget);
    expect(find.text('No profiles yet'), findsOneWidget);
    expect(find.textContaining('Save current settings…'), findsWidgets);
    expect(find.text('Perfis salvos'), findsNothing);
  });

  testWidgets('the empty state is in Portuguese and offers the save button', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text(pt.emptyTitle), findsOneWidget);
    expect(find.text(pt.saveCurrent), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'the list shows name, date, and what matches the current settings',
    (tester) async {
      await pump(
        tester,
        saved: [_profile('Quiet'), _profile('Dim', brightness: .3)],
      );

      expect(find.text('Dim'), findsOneWidget);
      expect(find.text('Quiet'), findsOneWidget);
      expect(find.text(pt.savedOn('2026-12-20 09:05')), findsNWidgets(2));
      // Only Quiet equals the default current settings.
      expect(find.text(pt.matchesCurrent), findsOneWidget);
      expect(find.text(pt.emptyTitle), findsNothing);
      expect(find.text(pt.count(2, 20)), findsOneWidget);
    },
  );

  testWidgets('every action has a tooltip', (tester) async {
    await pump(tester, saved: [_profile('Quiet')]);

    expect(find.byTooltip(pt.applyTooltip('Quiet')), findsOneWidget);
    expect(find.byTooltip(pt.updateTooltip('Quiet')), findsOneWidget);
    expect(find.byTooltip(pt.renameTooltip('Quiet')), findsOneWidget);
    expect(find.byTooltip(pt.deleteTooltip('Quiet')), findsOneWidget);
  });

  group('save', () {
    testWidgets('saves the current settings under the typed name', (
      tester,
    ) async {
      await pump(tester);
      rig.container
          .read(lightingProvider.notifier)
          .update((c) => c.copyWith(brightness: .6));

      await tester.tap(find.text(pt.saveCurrent));
      await tester.pumpAndSettle();
      expect(find.text(pt.saveDialogTitle), findsOneWidget);
      // No error before the user types.
      expect(find.text(pt.nameEmpty), findsNothing);
      await tester.enterText(find.byType(TextField), '  Cinema ');
      await tester.pump();
      await tester.tap(find.text(AppStrings.pt.common.save));
      await tester.pumpAndSettle();

      expect(names(), ['Cinema']);
      expect(
        rig.container.read(profilesProvider).single.lighting.brightness,
        .6,
      );
      expect(find.text(pt.saved('Cinema')), findsOneWidget);
      expect(find.text('Cinema'), findsOneWidget);
      expect(find.text(pt.matchesCurrent), findsOneWidget);
    });

    testWidgets('validates inline and keeps Save disabled until valid', (
      tester,
    ) async {
      await pump(tester, saved: [_profile('Quiet')]);
      await tester.tap(find.text(pt.saveCurrent));
      await tester.pumpAndSettle();
      FilledButton save() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, AppStrings.pt.common.save),
      );
      expect(save().onPressed, isNull);

      await tester.enterText(find.byType(TextField), '  ');
      await tester.pump();
      expect(find.text(pt.nameEmpty), findsOneWidget);
      expect(save().onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'QUIET');
      await tester.pump();
      expect(find.text(pt.nameDuplicate), findsOneWidget);
      expect(save().onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'x' * 41);
      await tester.pump();
      expect(find.text(pt.nameTooLong(40)), findsOneWidget);
      expect(save().onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'Loud');
      await tester.pump();
      expect(find.text(pt.nameTooLong(40)), findsNothing);
      expect(save().onPressed, isNotNull);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(names(), ['Loud', 'Quiet']);
    });

    testWidgets('cancel saves nothing', (tester) async {
      await pump(tester);
      await tester.tap(find.text(pt.saveCurrent));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Loud');
      await tester.tap(find.text(AppStrings.pt.common.cancel));
      await tester.pumpAndSettle();
      expect(names(), isEmpty);
    });

    testWidgets('the button is off at the limit and says why', (tester) async {
      await pump(
        tester,
        saved: [for (var i = 0; i < maxProfiles; i++) _profile('P $i')],
      );
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, pt.saveCurrent),
      );
      expect(button.onPressed, isNull);
      expect(find.text(pt.limitReached(maxProfiles)), findsOneWidget);
    });
  });

  group('apply', () {
    testWidgets('asks first, naming what changes and what stays', (
      tester,
    ) async {
      await pump(tester, saved: [_profile('Dim', brightness: .3)]);

      await tester.tap(find.text(pt.apply));
      await tester.pumpAndSettle();

      expect(find.text(pt.applyTitle('Dim')), findsOneWidget);
      expect(find.text(pt.applyChangesFans), findsOneWidget);
      expect(find.text(pt.applyChangesLighting), findsOneWidget);
      expect(find.text(pt.applyKeeps), findsOneWidget);
      expect(rig.container.read(lightingProvider).brightness, 1);

      await tester.tap(find.text(AppStrings.pt.common.cancel));
      await tester.pumpAndSettle();
      expect(rig.container.read(lightingProvider).brightness, 1);
      expect(rig.engine.sent, isEmpty);
    });

    testWidgets('confirming applies it and the profile matches', (
      tester,
    ) async {
      await pump(tester, saved: [_profile('Dim', brightness: .3)]);
      expect(find.text(pt.matchesCurrent), findsNothing);

      await tester.tap(find.text(pt.apply));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(pt.apply),
        ),
      );
      await tester.pumpAndSettle();

      expect(rig.container.read(lightingProvider).brightness, .3);
      expect(rig.engine.sent.whereType<SetLightingConfig>(), hasLength(1));
      expect(rig.engine.sent.whereType<SetFansConfig>(), hasLength(1));
      expect(find.text(pt.applied('Dim')), findsOneWidget);
      expect(find.text(pt.matchesCurrent), findsOneWidget);
    });
  });

  testWidgets('update asks first, then keeps the current settings', (
    tester,
  ) async {
    await pump(tester, saved: [_profile('Dim', brightness: .3)]);

    await tester.tap(find.byTooltip(pt.updateTooltip('Dim')));
    await tester.pumpAndSettle();
    expect(find.text(pt.updateTitle('Dim')), findsOneWidget);
    await tester.tap(find.text(AppStrings.pt.common.cancel));
    await tester.pumpAndSettle();
    expect(rig.container.read(profilesProvider).single.lighting.brightness, .3);

    await tester.tap(find.byTooltip(pt.updateTooltip('Dim')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(pt.update));
    await tester.pumpAndSettle();
    expect(rig.container.read(profilesProvider).single.lighting.brightness, 1);
  });

  group('rename', () {
    testWidgets('starts from the current name and renames', (tester) async {
      await pump(tester, saved: [_profile('Dim'), _profile('Loud')]);

      await tester.tap(find.byTooltip(pt.renameTooltip('Dim')));
      await tester.pumpAndSettle();
      expect(find.text(pt.renameDialogTitle), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Dim'), findsOneWidget);

      // Its own name is fine, another profile's name is not.
      await tester.enterText(find.byType(TextField), 'loud');
      await tester.pump();
      expect(find.text(pt.nameDuplicate), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'DIM');
      await tester.pump();
      expect(find.text(pt.nameDuplicate), findsNothing);
      await tester.enterText(find.byType(TextField), 'Evening');
      await tester.tap(find.text(AppStrings.pt.common.save));
      await tester.pumpAndSettle();

      expect(names(), ['Evening', 'Loud']);
      expect(find.text('Evening'), findsOneWidget);
    });
  });

  group('delete', () {
    testWidgets('asks first and then removes only that profile', (
      tester,
    ) async {
      await pump(tester, saved: [_profile('Dim'), _profile('Loud')]);

      await tester.tap(find.byTooltip(pt.deleteTooltip('Dim')));
      await tester.pumpAndSettle();
      expect(find.text(pt.deleteTitle('Dim')), findsOneWidget);
      await tester.tap(find.text(AppStrings.pt.common.cancel));
      await tester.pumpAndSettle();
      expect(names(), ['Dim', 'Loud']);

      await tester.tap(find.byTooltip(pt.deleteTooltip('Dim')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(pt.delete),
        ),
      );
      await tester.pumpAndSettle();
      expect(names(), ['Loud']);
      expect(rig.profiles.profiles.map((p) => p.name), ['Loud']);
    });
  });

  for (final strings in [AppStrings.en, AppStrings.pt]) {
    testWidgets('a full list does not overflow at the smallest window '
        '(${strings.language.name})', (tester) async {
      // 1040x680 window minus the sidebar and the top bar.
      await pump(
        tester,
        strings: strings,
        size: const Size(1040 - 232, 680 - 64),
        saved: [
          for (var i = 0; i < maxProfiles; i++)
            _profile('A rather long profile name number $i', id: 'p$i'),
        ],
      );
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pump();
      expect(tester.takeException(), isNull);

      // The dialogs fit too.
      await tester.tap(
        find.byTooltip(
          strings.profiles.applyTooltip('A rather long profile name number 9'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  }
}
