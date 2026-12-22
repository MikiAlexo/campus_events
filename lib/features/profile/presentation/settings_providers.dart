import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/preferences/preferences_store.dart';

/// Storage keys for the Profile screen settings.
const String themeModeSettingKey = 'settings_theme_mode';
const String notificationsSettingKey = 'settings_notifications_enabled';

/// User settings that persist across app restarts.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.notificationsEnabled = true,
  });

  final ThemeMode themeMode;
  final bool notificationsEnabled;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? notificationsEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

/// Loads settings from shared preferences and saves each change.
final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final PreferencesStore store = ref.watch(preferencesStoreProvider);
    return AppSettings(
      themeMode: _themeModeFromName(store.getString(themeModeSettingKey)),
      notificationsEnabled: store.getBool(notificationsSettingKey) ?? true,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    try {
      await ref
          .read(preferencesStoreProvider)
          .setString(themeModeSettingKey, mode.name);
    } catch (_) {
      // The setting still applies in memory when saving fails.
    }
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    try {
      await ref
          .read(preferencesStoreProvider)
          .setBool(notificationsSettingKey, enabled);
    } catch (_) {
      // The setting still applies in memory when saving fails.
    }
  }

  ThemeMode _themeModeFromName(String? name) {
    for (final ThemeMode mode in ThemeMode.values) {
      if (mode.name == name) {
        return mode;
      }
    }
    return ThemeMode.system;
  }
}
