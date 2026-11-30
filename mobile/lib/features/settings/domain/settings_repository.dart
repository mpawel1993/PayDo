import 'app_language.dart';
import 'app_theme_mode.dart';

abstract interface class SettingsRepository {
  Future<AppLanguage?> loadLanguage();

  Future<void> saveLanguage(AppLanguage language);

  Future<AppThemeMode?> loadThemeMode();

  Future<void> saveThemeMode(AppThemeMode mode);
}
