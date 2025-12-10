import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/services.dart';

class AlertsProvider with ChangeNotifier {
  final LocalStorageService _storageService;

  List<WeatherAlertModel> _alerts = [];
  bool _isLoading = false;

  List<WeatherAlertModel> get allAlerts => _alerts;
  List<WeatherAlertModel> get activeAlerts =>
      _alerts.where((a) => a.isActive).toList();
  List<WeatherAlertModel> get alertHistory =>
      _alerts.where((a) => !a.isActive).toList();
  int get activeAlertsCount => activeAlerts.length;
  bool get isLoading => _isLoading;

  AlertsProvider({required LocalStorageService storageService})
      : _storageService = storageService;

  Future<void> loadAlerts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _alerts = await _storageService.getAlerts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('AlertsProvider: failed to load alerts: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createAlert({
    required String alertType,
    required String location,
    required String threshold,
    required String severity,
    bool notificationsEnabled = true,
  }) async {
    try {
      final newAlert = WeatherAlertModel(
        id: const Uuid().v4(),
        alertType: alertType,
        location: location,
        threshold: threshold,
        severity: severity,
        isActive: true,
        createdAt: DateTime.now(),
        notificationsEnabled: notificationsEnabled,
      );

      _alerts.add(newAlert);
      await _storageService.saveAlert(newAlert);
      notifyListeners();
    } catch (e) {
      debugPrint('AlertsProvider: failed to create alert: $e');
    }
  }

  Future<void> updateAlert(WeatherAlertModel updatedAlert) async {
    try {
      final index = _alerts.indexWhere((a) => a.id == updatedAlert.id);
      if (index != -1) {
        _alerts[index] = updatedAlert;
        await _storageService.saveAlert(updatedAlert);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('AlertsProvider: failed to update alert: $e');
    }
  }

  Future<void> deleteAlert(String alertId) async {
    try {
      _alerts.removeWhere((a) => a.id == alertId);
      await _storageService.deleteAlert(alertId);
      notifyListeners();
    } catch (e) {
      debugPrint('AlertsProvider: failed to delete alert: $e');
    }
  }

  Future<void> toggleAlertStatus(String alertId) async {
    try {
      final alert = _alerts.firstWhere((a) => a.id == alertId);
      final updatedAlert = alert.copyWith(isActive: !alert.isActive);
      await updateAlert(updatedAlert);
    } catch (e) {
      debugPrint('AlertsProvider: failed to toggle alert status: $e');
    }
  }

  Future<void> triggerAlert(String alertId) async {
    try {
      final alert = _alerts.firstWhere((a) => a.id == alertId);
      final updatedAlert = alert.copyWith(triggeredAt: DateTime.now());
      await updateAlert(updatedAlert);
    } catch (e) {
      debugPrint('AlertsProvider: failed to trigger alert: $e');
    }
  }

  Future<void> toggleNotifications(String alertId) async {
    try {
      final alert = _alerts.firstWhere((a) => a.id == alertId);
      final updatedAlert =
          alert.copyWith(notificationsEnabled: !alert.notificationsEnabled);
      await updateAlert(updatedAlert);
    } catch (e) {
      debugPrint('AlertsProvider: failed to toggle notifications: $e');
    }
  }

  Future<void> clearHistory() async {
    try {
      final alertIds = alertHistory.map((a) => a.id).toList();
      for (final id in alertIds) {
        await deleteAlert(id);
      }
    } catch (e) {
      debugPrint('AlertsProvider: failed to clear history: $e');
    }
  }
}
