/// Colour theme of the app; [system] follows the phone's light/dark setting.
enum AppThemeMode {
  system,
  light,
  dark;

  /// The app was dark only before the setting existed.
  static const fallback = AppThemeMode.dark;

  /// Null for null or an unknown name (stored by a newer version).
  static AppThemeMode? fromName(String? name) => values.asNameMap()[name];
}
