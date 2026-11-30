import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/features/settings/application/theme_mode_state.dart';
import 'package:paydo/features/settings/domain/app_theme_mode.dart';

import '../../../support/fakes/in_memory_settings_repository.dart';
import '../../../support/overrides.dart';

ProviderContainer _container(InMemorySettingsRepository repository) {
  final container = ProviderContainer(overrides: settingsOverrides(repository));
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('loads dark when nothing is saved, else the saved mode', () async {
    expect(await _container(InMemorySettingsRepository()).read(themeModeState.future), AppThemeMode.dark);
    expect(await _container(InMemorySettingsRepository(themeMode: AppThemeMode.light)).read(themeModeState.future), AppThemeMode.light);
  });

  test('setThemeMode() updates the state and persists it; the current mode is not written again', () async {
    final repository = InMemorySettingsRepository();
    final container = _container(repository);
    await container.read(themeModeState.future);

    await container.read(themeModeState.notifier).setThemeMode(AppThemeMode.light);
    await container.read(themeModeState.notifier).setThemeMode(AppThemeMode.light);

    expect(container.read(themeModeState).value, AppThemeMode.light);
    expect(repository.themeMode, AppThemeMode.light);
    expect(repository.themeSaveCount, 1);
  });
}
