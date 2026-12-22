import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/explore/application/effect_filter.dart';
import 'package:lumivent/features/explore/presentation/widgets/explore_filters.dart';
import 'package:material_ui/material_ui.dart';

import '../../goldens/golden_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The real interface font: a measurement with the test binding's default
  // Ahem font says nothing about the text the user sees.
  setUpAll(loadGoldenFonts);

  for (final entry in {'en': AppStrings.en, 'pt': AppStrings.pt}.entries) {
    testWidgets('search hint fits the search field in ${entry.key}', (
      tester,
    ) async {
      final strings = entry.value;
      final hint = strings.explore.searchHint;
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        AppStringsScope(
          strings: strings,
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.noScaling),
              child: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ExploreFilters(
                    controller: controller,
                    support: SupportFilter.all,
                    tag: null,
                    publisher: null,
                    tags: const [],
                    publishers: const [],
                    onQuery: () {},
                    onSupport: (_) {},
                    onTag: (_) {},
                    onPublisher: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final hintText = find.descendant(
        of: find.byKey(const Key('explore-search')),
        matching: find.text(hint),
      );
      expect(hintText, findsOneWidget);

      final paragraph = tester.renderObject<RenderParagraph>(hintText);
      // The unwrapped width of the hint against the width it was given: when
      // the field is too narrow the hint is cut with an ellipsis and the
      // unwrapped width is larger.
      final fullWidth = paragraph.getMaxIntrinsicWidth(double.infinity);
      expect(
        fullWidth,
        lessThanOrEqualTo(paragraph.size.width),
        reason:
            '"$hint" needs ${fullWidth.toStringAsFixed(1)} px but the hint '
            'area is ${paragraph.size.width.toStringAsFixed(1)} px wide',
      );
      expect(paragraph.didExceedMaxLines, isFalse);
    });
  }
}
