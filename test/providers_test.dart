import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/providers/providers.dart';
import 'package:weather_app/services/services.dart';
import 'package:weather_app/models/models.dart';

/// Fake LocalStorageService to avoid platform SharedPreferences in tests.
class FakeLocalStorageService implements LocalStorageService {
  String _tempUnit = 'C';
  String _theme = 'light';
  bool _notifications = true;

  @override
  Future<void> init() async {}

  @override
  Future<bool> setTemperatureUnit(String unit) async {
    _tempUnit = unit;
    return true;
  }

  @override
  String getTemperatureUnit() => _tempUnit;

  @override
  Future<bool> setThemeMode(String mode) async {
    _theme = mode;
    return true;
  }

  @override
  String getThemeMode() => _theme;

  @override
  Future<bool> setNotificationsEnabled(bool enabled) async {
    _notifications = enabled;
    return true;
  }

  @override
  bool getNotificationsEnabled() => _notifications;

  // Alert methods
  @override
  Future<bool> saveAlert(WeatherAlertModel alert) async => true;
  @override
  Future<List<WeatherAlertModel>> getAlerts() async => [];
  @override
  Future<bool> deleteAlert(String alertId) async => true;

  // Other methods are no-ops for tests
  @override
  Future<bool> saveFavoriteCity(dynamic city) async => true;
  @override
  Future<List<FavoriteCityModel>> getFavoriteCities() async =>
      <FavoriteCityModel>[];
  @override
  Future<bool> removeFavoriteCity(String cityId) async => true;
  @override
  Future<bool> isFavorite(String cityId) async => false;
  @override
  Future<bool> saveRecentSearch(String cityName) async => true;
  @override
  Future<List<String>> getRecentSearches() async => [];
  @override
  Future<bool> clearRecentSearches() async => true;
  @override
  Future<bool> cacheLastWeather(dynamic weather) async => true;
  @override
  Future<WeatherModel?> getCachedWeather() async => null;
  @override
  Future<bool> clearAllData() async => true;
}

void main() {
  group('SettingsProvider', () {
    late SettingsProvider settingsProvider;

    setUp(() {
      final storage = FakeLocalStorageService();
      settingsProvider = SettingsProvider(storageService: storage);
    });

    test('Initial state is correct', () {
      expect(settingsProvider.temperatureUnit, 'C');
      expect(settingsProvider.themeMode, 'light');
      expect(settingsProvider.notificationsEnabled, true);
    });

    test('convertTemperature converts correctly', () {
      settingsProvider.setTemperatureUnit('C');
      expect(settingsProvider.convertTemperature(0), 0);

      settingsProvider.setTemperatureUnit('F');
      expect(settingsProvider.convertTemperature(0), 32);
      expect(settingsProvider.convertTemperature(100), 212);
    });

    test('getTemperatureSymbol returns correct symbol', () {
      settingsProvider.setTemperatureUnit('C');
      expect(settingsProvider.getTemperatureSymbol(), '°C');

      settingsProvider.setTemperatureUnit('F');
      expect(settingsProvider.getTemperatureSymbol(), '°F');
    });

    test('setTemperatureUnit updates unit', () {
      settingsProvider.setTemperatureUnit('F');
      expect(settingsProvider.temperatureUnit, 'F');

      settingsProvider.setTemperatureUnit('C');
      expect(settingsProvider.temperatureUnit, 'C');
    });

    test('setThemeMode updates theme', () {
      settingsProvider.setThemeMode('dark');
      expect(settingsProvider.themeMode, 'dark');

      settingsProvider.setThemeMode('light');
      expect(settingsProvider.themeMode, 'light');
    });

    test('toggleNotifications toggles state', () {
      expect(settingsProvider.notificationsEnabled, true);
      settingsProvider.toggleNotifications();
      expect(settingsProvider.notificationsEnabled, false);
      settingsProvider.toggleNotifications();
      expect(settingsProvider.notificationsEnabled, true);
    });

    test('setNotifications sets state', () {
      settingsProvider.setNotifications(false);
      expect(settingsProvider.notificationsEnabled, false);

      settingsProvider.setNotifications(true);
      expect(settingsProvider.notificationsEnabled, true);
    });
  });
}
