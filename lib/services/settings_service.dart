import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  static const _themeModeKey = 'settings.theme_mode';
  static const _notificationsEnabledKey = 'settings.notifications_enabled';
  static const _lastSelectedLocationIdKey = 'settings.last_selected_location_id';

  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;
  String? _lastSelectedLocationId;
  bool _initialized = false;

  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;
  String? get lastSelectedLocationId => _lastSelectedLocationId;
  bool get initialized => _initialized;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_themeModeKey);
      _themeMode = switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.system,
      };

      _notificationsEnabled = prefs.getBool(_notificationsEnabledKey) ?? true;
      _lastSelectedLocationId = prefs.getString(_lastSelectedLocationIdKey);
    } catch (e) {
      debugPrint('Failed to load settings: $e');
      _themeMode = ThemeMode.system;
      _notificationsEnabled = true;
      _lastSelectedLocationId = null;
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _themeModeKey,
        switch (mode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        },
      );
    } catch (e) {
      debugPrint('Failed to persist themeMode: $e');
    }
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_notificationsEnabledKey, enabled);
    } catch (e) {
      debugPrint('Failed to persist notificationsEnabled: $e');
    }
  }

  Future<void> setLastSelectedLocationId(String locationId) async {
    _lastSelectedLocationId = locationId;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastSelectedLocationIdKey, locationId);
    } catch (e) {
      debugPrint('Failed to persist lastSelectedLocationId: $e');
    }
  }
}
