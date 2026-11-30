import 'package:paydo/features/settings/domain/app_language.dart';
import 'package:paydo/features/settings/domain/app_theme_mode.dart';
import 'package:paydo/features/settings/domain/settings_repository.dart';

final class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({this.language, this.themeMode});

  AppLanguage? language;
  AppThemeMode? themeMode;
  int saveCount = 0;
  int themeSaveCount = 0;

  @override
  Future<AppLanguage?> loadLanguage() async => language;

  @override
  Future<void> saveLanguage(AppLanguage language) async {
    this.language = language;
    saveCount++;
  }

  @override
  Future<AppThemeMode?> loadThemeMode() async => themeMode;

  @override
  Future<void> saveThemeMode(AppThemeMode mode) async {
    themeMode = mode;
    themeSaveCount++;
  }
}
