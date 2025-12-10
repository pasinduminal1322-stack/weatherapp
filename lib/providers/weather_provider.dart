import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherApiService _apiService;
  final LocalStorageService _storageService;

  WeatherModel? _currentWeather;
  ForecastModel? _forecast;
  bool _isLoading = false;
  String? _error;
  String _selectedCity = 'London';

  WeatherModel? get currentWeather => _currentWeather;
  ForecastModel? get forecast => _forecast;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCity => _selectedCity;

  WeatherProvider({
    required WeatherApiService apiService,
    required LocalStorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<void> fetchWeatherByCity(String cityName) async {
    _setLoading(true);
    _error = null;

    try {
      final weather = await _apiService.getCurrentWeatherByCity(cityName);
      _currentWeather = weather;
      _selectedCity = cityName;

      await _storageService.cacheLastWeather(weather);

      await _storageService.saveRecentSearch(cityName);

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> fetchWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final weather = await _apiService.getCurrentWeatherByCoordinates(
        latitude: latitude,
        longitude: longitude,
      );
      _currentWeather = weather;
      _selectedCity = weather.cityName;

      await _storageService.cacheLastWeather(weather);

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> fetchForecastByCity(String cityName) async {
    _setLoading(true);
    _error = null;

    try {
      final forecast = await _apiService.getForecastByCity(cityName);
      _forecast = forecast;

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> fetchForecastByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final forecast = await _apiService.getForecastByCoordinates(
        latitude: latitude,
        longitude: longitude,
      );
      _forecast = forecast;

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> fetchWeatherAndForecast(String cityName) async {
    _setLoading(true);
    _error = null;

    try {
      final weather = await _apiService.getCurrentWeatherByCity(cityName);
      final forecast = await _apiService.getForecastByCity(cityName);

      _currentWeather = weather;
      _forecast = forecast;
      _selectedCity = cityName;

      await _storageService.cacheLastWeather(weather);

      await _storageService.saveRecentSearch(cityName);

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadCachedWeather() async {
    try {
      final cached = await _storageService.getCachedWeather();
      if (cached != null) {
        _currentWeather = cached;
        _selectedCity = cached.cityName;
        notifyListeners();
      }
    // ignore: empty_catches
    } catch (e) {}
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> refreshWeather() async {
    if (_currentWeather != null) {
      await fetchWeatherByCity(_selectedCity);
    }
  }
}
