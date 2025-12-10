import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../models/models.dart';

class LocalStorageService {
  static const String _favoritesKey = 'favorites_cities';
  static const String _recentSearchKey = 'recent_searches';
  static const String _lastWeatherKey = 'last_weather';
  static const String _temperatureUnitKey = 'temperature_unit'; // C or F
  static const String _themeModeKey = 'theme_mode'; // light or dark
  static const String _notificationsKey = 'notifications_enabled';
  static const String _alertsKey = 'weather_alerts';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<bool> saveFavoriteCity(FavoriteCityModel city) async {
    try {
      List<FavoriteCityModel> favorites = await getFavoriteCities();

      int index = favorites.indexWhere((c) => c.id == city.id);
      if (index != -1) {
        favorites[index] = city;
      } else {
        favorites.add(city);
      }

      final jsonList = favorites.map((c) => jsonEncode(c.toJson())).toList();
      return await _prefs.setStringList(_favoritesKey, jsonList);
    } catch (e) {
      return false;
    }
  }

  Future<List<FavoriteCityModel>> getFavoriteCities() async {
    try {
      final List<String>? jsonList = _prefs.getStringList(_favoritesKey);
      if (jsonList == null) return [];

      return jsonList
          .map((json) => FavoriteCityModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> removeFavoriteCity(String cityId) async {
    try {
      List<FavoriteCityModel> favorites = await getFavoriteCities();
      favorites.removeWhere((c) => c.id == cityId);

      final jsonList = favorites.map((c) => jsonEncode(c.toJson())).toList();
      return await _prefs.setStringList(_favoritesKey, jsonList);
    } catch (e) {
      return false;
    }
  }

  Future<bool> isFavorite(String cityId) async {
    try {
      List<FavoriteCityModel> favorites = await getFavoriteCities();
      return favorites.any((c) => c.id == cityId);
    } catch (e) {
      return false;
    }
  }

  Future<bool> saveRecentSearch(String cityName) async {
    try {
      List<String> recentSearches =
          _prefs.getStringList(_recentSearchKey) ?? [];

      recentSearches.remove(cityName);

      recentSearches.insert(0, cityName);

      if (recentSearches.length > 10) {
        recentSearches = recentSearches.sublist(0, 10);
      }

      return await _prefs.setStringList(_recentSearchKey, recentSearches);
    } catch (e) {
      return false;
    }
  }

  Future<List<String>> getRecentSearches() async {
    try {
      return _prefs.getStringList(_recentSearchKey) ?? [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> clearRecentSearches() async {
    try {
      return await _prefs.remove(_recentSearchKey);
    } catch (e) {
      return false;
    }
  }

  Future<bool> cacheLastWeather(WeatherModel weather) async {
    try {
      final json = jsonEncode(weather.toJson());
      return await _prefs.setString(_lastWeatherKey, json);
    } catch (e) {
      return false;
    }
  }

  Future<WeatherModel?> getCachedWeather() async {
    try {
      final json = _prefs.getString(_lastWeatherKey);
      if (json == null) return null;

      return WeatherModel.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  Future<bool> setTemperatureUnit(String unit) async {
    return await _prefs.setString(_temperatureUnitKey, unit);
  }

  String getTemperatureUnit() {
    return _prefs.getString(_temperatureUnitKey) ?? 'C';
  }

  Future<bool> setThemeMode(String mode) async {
    return await _prefs.setString(_themeModeKey, mode);
  }

  String getThemeMode() {
    return _prefs.getString(_themeModeKey) ?? 'light';
  }

  Future<bool> setNotificationsEnabled(bool enabled) async {
    return await _prefs.setBool(_notificationsKey, enabled);
  }

  bool getNotificationsEnabled() {
    return _prefs.getBool(_notificationsKey) ?? true;
  }

  Future<bool> saveAlert(WeatherAlertModel alert) async {
    try {
      List<WeatherAlertModel> alerts = await getAlerts();

      int index = alerts.indexWhere((a) => a.id == alert.id);
      if (index != -1) {
        alerts[index] = alert;
      } else {
        alerts.add(alert);
      }

      final jsonList = alerts.map((a) => jsonEncode(a.toJson())).toList();
      return await _prefs.setStringList(_alertsKey, jsonList);
    } catch (e) {
      debugPrint('Error saving alert: $e');
      return false;
    }
  }

  Future<List<WeatherAlertModel>> getAlerts() async {
    try {
      final List<String>? jsonList = _prefs.getStringList(_alertsKey);
      if (jsonList == null) return [];

      return jsonList
          .map((json) => WeatherAlertModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      debugPrint('Error getting alerts: $e');
      return [];
    }
  }

  Future<bool> deleteAlert(String alertId) async {
    try {
      List<WeatherAlertModel> alerts = await getAlerts();
      alerts.removeWhere((a) => a.id == alertId);

      final jsonList = alerts.map((a) => jsonEncode(a.toJson())).toList();
      return await _prefs.setStringList(_alertsKey, jsonList);
    } catch (e) {
      debugPrint('Error deleting alert: $e');
      return false;
    }
  }

  Future<bool> clearAllData() async {
    return await _prefs.clear();
  }
}
