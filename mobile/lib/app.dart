import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/generated/app_localizations.dart';
import 'core/testing/test_id.dart';
import 'core/testing/test_ids.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/navigation/presentation/app_shell.dart';
import 'features/settings/application/language_state.dart';
import 'features/settings/application/theme_mode_state.dart';
import 'features/settings/domain/app_language.dart';
import 'features/settings/domain/app_theme_mode.dart';

final _lightTheme = buildAppTheme(AppColors.light);
final _darkTheme = buildAppTheme(AppColors.dark);

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageAsync = ref.watch(languageState);
    final language = languageAsync.value ?? (languageAsync.hasError ? AppLanguage.fallback : null);
    final themeAsync = ref.watch(themeModeState);
    final mode = themeAsync.value ?? (themeAsync.hasError ? AppThemeMode.fallback : null);
    if (language == null || mode == null) {
      // Settings not loaded yet: the phone's background, so a light phone does not flash dark.
      final phone = View.of(context).platformDispatcher.platformBrightness == Brightness.light ? AppColors.light : AppColors.dark;
      return ColoredBox(color: phone.background, child: const SizedBox.expand()).testId(TestIds.appLoading);
    }
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: switch (mode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      debugShowCheckedModeBanner: false,
      locale: Locale(language.code),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(value: systemOverlayStyle(context.colors), child: child!),
      home: const AppShell(),
    );
  }
}
