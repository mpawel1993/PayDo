import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/app.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/features/settings/domain/app_language.dart';
import 'package:paydo/features/settings/domain/app_theme_mode.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/features/navigation/presentation/app_shell.dart';
import 'package:paydo/features/settings/presentation/settings_page.dart';

import '../../../support/fakes/in_memory_bills_repository.dart';
import '../../../support/fakes/in_memory_settings_repository.dart';
import '../../../support/overrides.dart';
import '../../../support/pump_app.dart';

Finder _id(String id) => find.byKey(ValueKey<String>(id));

String _text(WidgetTester tester, String id) => tester.widget<Text>(find.descendant(of: _id(id), matching: find.byType(Text)).first).data!;

AppLanguage? _selected(WidgetTester tester) => tester.widget<RadioGroup<AppLanguage>>(find.byType(RadioGroup<AppLanguage>)).groupValue;

AppThemeMode? _selectedTheme(WidgetTester tester) =>
    tester.widget<RadioGroup<AppThemeMode>>(find.byType(RadioGroup<AppThemeMode>)).groupValue;

void main() {
  testWidgets('shows title, language label and both options in Polish', (tester) async {
    await pumpApp(tester, const SettingsPage());
    await tester.pump();

    expect(_id(TestIds.settingsPage), findsOneWidget);
    expect(_text(tester, TestIds.settingsTitle), 'Ustawienia');
    expect(_text(tester, TestIds.settingsLanguageLabel), 'Język');
    expect(_text(tester, TestIds.settingsLanguageOptionPl), 'Polski');
    expect(_text(tester, TestIds.settingsLanguageOptionEn), 'Angielski');
    expect(_selected(tester), AppLanguage.pl);
  });

  testWidgets('shows the texts in English for the en locale', (tester) async {
    await pumpApp(
      tester,
      const SettingsPage(),
      locale: const Locale('en'),
      settings: InMemorySettingsRepository(language: AppLanguage.en),
    );
    await tester.pump();

    expect(_text(tester, TestIds.settingsTitle), 'Settings');
    expect(_text(tester, TestIds.settingsLanguageLabel), 'Language');
    expect(_text(tester, TestIds.settingsLanguageOptionPl), 'Polish');
    expect(_text(tester, TestIds.settingsLanguageOptionEn), 'English');
    expect(_selected(tester), AppLanguage.en);
  });

  testWidgets('selecting English in the app switches every text to English and saves it', (tester) async {
    final repository = InMemorySettingsRepository();
    await tester.pumpWidget(
      ProviderScope(overrides: [...settingsOverrides(repository), ...billsOverrides(InMemoryBillsRepository())], child: const App()),
    );
    await tester.pumpAndSettle();

    await tester.tap(_id(TestIds.navigationTabSettings));
    await tester.pumpAndSettle();
    await tester.tap(_id(TestIds.settingsLanguageOptionEn));
    await tester.pumpAndSettle();

    expect(repository.language, AppLanguage.en);
    expect(_text(tester, TestIds.settingsTitle), 'Settings');
    expect(find.text('Bills'), findsOneWidget);
    expect(find.text('Rachunki'), findsNothing);
    expect(_selected(tester), AppLanguage.en);

    await tester.tap(_id(TestIds.settingsLanguageOptionPl));
    await tester.pumpAndSettle();

    expect(repository.language, AppLanguage.pl);
    expect(_text(tester, TestIds.settingsTitle), 'Ustawienia');
  });

  for (final (locale, label, system, light, dark) in [
    ('pl', 'Motyw', 'Systemowy', 'Jasny', 'Ciemny'),
    ('en', 'Theme', 'System', 'Light', 'Dark'),
  ]) {
    testWidgets('shows the theme options, dark selected by default ($locale)', (tester) async {
      await pumpApp(tester, const SettingsPage(), locale: Locale(locale));
      await tester.pump();

      expect(_text(tester, TestIds.settingsThemeLabel), label);
      expect(_text(tester, TestIds.settingsThemeOptionSystem), system);
      expect(_text(tester, TestIds.settingsThemeOptionLight), light);
      expect(_text(tester, TestIds.settingsThemeOptionDark), dark);
      expect(_id(TestIds.settingsThemeOptions), findsOneWidget);
      expect(_selectedTheme(tester), AppThemeMode.dark);
    });
  }

  testWidgets('selecting "Jasny" switches the whole app to the light palette and saves it', (tester) async {
    final repository = InMemorySettingsRepository();
    await tester.pumpWidget(
      ProviderScope(overrides: [...settingsOverrides(repository), ...billsOverrides(InMemoryBillsRepository())], child: const App()),
    );
    await tester.pumpAndSettle();

    await tester.tap(_id(TestIds.navigationTabSettings));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_id(TestIds.settingsThemeOptionLight));
    await tester.tap(_id(TestIds.settingsThemeOptionLight));
    await tester.pumpAndSettle();

    expect(repository.themeMode, AppThemeMode.light);
    expect(_selectedTheme(tester), AppThemeMode.light);
    expect(AppColors.of(tester.element(find.byType(AppShell))), AppColors.light);
  });
}
