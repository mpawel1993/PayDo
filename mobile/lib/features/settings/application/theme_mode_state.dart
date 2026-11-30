import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_theme_mode.dart';
import 'settings_providers.dart';

final themeModeState = AsyncNotifierProvider<ThemeModeNotifier, AppThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends AsyncNotifier<AppThemeMode> {
  @override
  Future<AppThemeMode> build() async => (await ref.watch(settingsFacadeProvider.future)).themeMode();

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (state.value == mode) return;
    await (await ref.read(settingsFacadeProvider.future)).changeThemeMode(mode);
    state = AsyncData(mode);
  }
}
