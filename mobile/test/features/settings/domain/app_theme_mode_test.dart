import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/features/settings/domain/app_theme_mode.dart';

void main() {
  test('system, light and dark; dark when nothing was chosen', () {
    expect(AppThemeMode.values, [AppThemeMode.system, AppThemeMode.light, AppThemeMode.dark]);
    expect(AppThemeMode.fallback, AppThemeMode.dark);
  });

  test('fromName() maps stored names, null for unknown or null', () {
    for (final mode in AppThemeMode.values) {
      expect(AppThemeMode.fromName(mode.name), mode);
    }
    expect(AppThemeMode.fromName('sepia'), isNull);
    expect(AppThemeMode.fromName(null), isNull);
  });
}
