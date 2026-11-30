import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/app.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/features/navigation/presentation/app_shell.dart';
import 'package:paydo/features/settings/domain/app_language.dart';
import 'package:paydo/features/settings/domain/app_theme_mode.dart';

import 'support/fakes/in_memory_bills_repository.dart';
import 'support/fakes/in_memory_settings_repository.dart';
import 'support/overrides.dart';

Future<void> _pump(WidgetTester tester, InMemorySettingsRepository repository) => tester.pumpWidget(
  ProviderScope(overrides: [...settingsOverrides(repository), ...billsOverrides(InMemoryBillsRepository())], child: const App()),
);

void main() {
  testWidgets('shows only the background while the language is loading, then the shell', (tester) async {
    await _pump(tester, InMemorySettingsRepository());

    expect(find.byKey(const ValueKey<String>(TestIds.appLoading)), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>(TestIds.appLoading)), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('takes the window title from l10n', (tester) async {
    await _pump(tester, InMemorySettingsRepository());
    await tester.pumpAndSettle();

    expect(tester.widget<Title>(find.byType(Title)).title, 'PayDo');
  });

  testWidgets('uses Polish by default', (tester) async {
    await _pump(tester, InMemorySettingsRepository());
    await tester.pumpAndSettle();

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).locale, const Locale('pl'));
  });

  testWidgets('uses the saved language', (tester) async {
    await _pump(tester, InMemorySettingsRepository(language: AppLanguage.en));
    await tester.pumpAndSettle();

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).locale, const Locale('en'));
  });

  testWidgets('MaterialApp has the light and dark Aura themes, dark by default, and supports pl + en', (tester) async {
    await _pump(tester, InMemorySettingsRepository());
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.darkTheme?.scaffoldBackgroundColor, AppColors.dark.background);
    expect(app.theme?.scaffoldBackgroundColor, AppColors.light.background);
    expect(app.theme?.extension<AppColors>(), AppColors.light);
    expect(app.debugShowCheckedModeBanner, isFalse);
    expect(app.supportedLocales, containsAll(const [Locale('pl'), Locale('en')]));
  });

  for (final (mode, expected) in [(AppThemeMode.system, ThemeMode.system), (AppThemeMode.light, ThemeMode.light)]) {
    testWidgets('uses the saved theme mode ($mode)', (tester) async {
      await _pump(tester, InMemorySettingsRepository(themeMode: mode));
      await tester.pumpAndSettle();

      expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, expected);
    });
  }

  testWidgets('"system" follows the phone: light phone -> light palette', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await _pump(tester, InMemorySettingsRepository(themeMode: AppThemeMode.system));
    await tester.pumpAndSettle();

    expect(AppColors.of(tester.element(find.byType(AppShell))), AppColors.light);
  });
}
