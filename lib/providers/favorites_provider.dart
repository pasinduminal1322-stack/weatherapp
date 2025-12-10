import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';

class FavoritesProvider with ChangeNotifier {
  final LocalStorageService _storageService;

  List<FavoriteCityModel> _favorites = [];
  bool _isLoading = false;

  List<FavoriteCityModel> get favorites => _favorites;
  bool get isLoading => _isLoading;
  int get favoriteCount => _favorites.length;

  FavoritesProvider({required LocalStorageService storageService})
      : _storageService = storageService;

  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      _favorites = await _storageService.getFavoriteCities();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addFavorite(FavoriteCityModel city) async {
    try {
      await _storageService.saveFavoriteCity(city);
      _favorites.add(city);
      notifyListeners();
    // ignore: empty_catches
    } catch (e) {}
  }

  Future<void> removeFavorite(String cityId) async {
    try {
      await _storageService.removeFavoriteCity(cityId);
      _favorites.removeWhere((c) => c.id == cityId);
      notifyListeners();
    // ignore: empty_catches
    } catch (e) {}
  }

  bool isFavorite(String cityId) {
    return _favorites.any((c) => c.id == cityId);
  }

  FavoriteCityModel? getFavoriteById(String cityId) {
    try {
      return _favorites.firstWhere((c) => c.id == cityId);
    } catch (e) {
      return null;
    }
  }

  Future<void> clearAllFavorites() async {
    try {
      _favorites.clear();
      await _storageService.clearAllData();
      notifyListeners();
    // ignore: empty_catches
    } catch (e) {}
  }

  Future<void> updateFavorite(FavoriteCityModel city) async {
    try {
      await _storageService.saveFavoriteCity(city);
      final index = _favorites.indexWhere((c) => c.id == city.id);
      if (index != -1) {
        _favorites[index] = city;
      }
      notifyListeners();
    // ignore: empty_catches
    } catch (e) {}
  }
}
