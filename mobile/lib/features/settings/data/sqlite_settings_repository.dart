import 'package:sqflite/sqflite.dart';

import '../../../core/db/app_database.dart';
import '../domain/app_language.dart';
import '../domain/app_theme_mode.dart';
import '../domain/settings_repository.dart';

final class SqliteSettingsRepository implements SettingsRepository {
  const SqliteSettingsRepository(this._database);

  static const table = 'user_settings';
  static const languageKey = 'language';
  static const themeModeKey = 'theme_mode';

  final AppDatabase _database;

  Future<String?> _load(String key) async =>
      (await _database.db.query(table, columns: ['value'], where: 'key = ?', whereArgs: [key], limit: 1)).firstOrNull?['value'] as String?;

  Future<void> _save(String key, String value) =>
      _database.db.insert(table, {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<AppLanguage?> loadLanguage() async => AppLanguage.fromCode(await _load(languageKey));

  @override
  Future<void> saveLanguage(AppLanguage language) => _save(languageKey, language.code);

  @override
  Future<AppThemeMode?> loadThemeMode() async => AppThemeMode.fromName(await _load(themeModeKey));

  @override
  Future<void> saveThemeMode(AppThemeMode mode) => _save(themeModeKey, mode.name);
}
