import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/i18n/app_strings.dart';
import '../core/i18n/app_strings_scope.dart';
import '../core/i18n/strings_provider.dart';
import '../core/ui/theme.dart';
import '../features/preferences/preferences.dart';
import 'navigation/router.dart';

class WeApp extends ConsumerWidget {
  const WeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final themeMode = ref.watch(preferencesProvider.select((p) => p.themeMode));
    return AppStringsScope(
      strings: strings,
      child: MaterialApp.router(
        title: 'Lumivent',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: _materialThemeMode(themeMode),
        locale: strings.locale,
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: ref.watch(routerProvider),
      ),
    );
  }
}

ThemeMode _materialThemeMode(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => ThemeMode.system,
  AppThemeMode.light => ThemeMode.light,
  AppThemeMode.dark => ThemeMode.dark,
};
