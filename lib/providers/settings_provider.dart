import 'package:flutter/material.dart';
import '../services/services.dart';

class SettingsProvider with ChangeNotifier {
  final LocalStorageService _storageService;

  String _temperatureUnit = 'C';
  String _themeMode = 'light';
  bool _notificationsEnabled = true;

  SettingsProvider({required LocalStorageService storageService})
      : _storageService = storageService {
    try {
      _temperatureUnit = _storageService.getTemperatureUnit();
      _themeMode = _storageService.getThemeMode();
      _notificationsEnabled = _storageService.getNotificationsEnabled();
    } catch (e) {
      debugPrint('SettingsProvider: failed to load persisted settings: $e');
    }
  }

  String get temperatureUnit => _temperatureUnit;
  String get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;

  double convertTemperature(double celsius) {
    if (_temperatureUnit == 'F') {
      return (celsius * 9 / 5) + 32;
    }
    return celsius;
  }

  String getTemperatureSymbol() {
    return _temperatureUnit == 'C' ? '°C' : '°F';
  }

  void setTemperatureUnit(String unit) {
    _temperatureUnit = unit;
    try {
      _storageService.setTemperatureUnit(unit);
    } catch (e) {
      debugPrint('SettingsProvider: failed to persist temperature unit: $e');
    }
    notifyListeners();
  }

  void setThemeMode(String mode) {
    _themeMode = mode;
    try {
      _storageService.setThemeMode(mode);
    } catch (e) {
      debugPrint('SettingsProvider: failed to persist theme mode: $e');
    }
    notifyListeners();
  }

  void toggleNotifications() {
    _notificationsEnabled = !_notificationsEnabled;
    try {
      _storageService.setNotificationsEnabled(_notificationsEnabled);
    } catch (e) {
      debugPrint(
          'SettingsProvider: failed to persist notifications setting: $e');
    }
    notifyListeners();
  }

  void setNotifications(bool enabled) {
    _notificationsEnabled = enabled;
    try {
      _storageService.setNotificationsEnabled(enabled);
    } catch (e) {
      debugPrint(
          'SettingsProvider: failed to persist notifications setting: $e');
    }
    notifyListeners();
  }

  Brightness getThemeBrightness() {
    return _themeMode == 'dark' ? Brightness.dark : Brightness.light;
  }
}
