class WeatherAlertModel {
  final String id;
  final String alertType;
  final String location;
  final String threshold;
  final String severity;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? triggeredAt;
  final bool notificationsEnabled;

  WeatherAlertModel({
    required this.id,
    required this.alertType,
    required this.location,
    required this.threshold,
    required this.severity,
    this.isActive = true,
    required this.createdAt,
    this.triggeredAt,
    this.notificationsEnabled = true,
  });

  factory WeatherAlertModel.fromJson(Map<String, dynamic> json) {
    return WeatherAlertModel(
      id: json['id'] ?? '',
      alertType: json['alertType'] ?? 'rain',
      location: json['location'] ?? 'Current Location',
      threshold: json['threshold'] ?? '',
      severity: json['severity'] ?? 'moderate',
      isActive: json['isActive'] ?? true,
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      triggeredAt: json['triggeredAt'] != null
          ? DateTime.parse(json['triggeredAt'] as String)
          : null,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'alertType': alertType,
      'location': location,
      'threshold': threshold,
      'severity': severity,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'triggeredAt': triggeredAt?.toIso8601String(),
      'notificationsEnabled': notificationsEnabled,
    };
  }

  WeatherAlertModel copyWith({
    String? id,
    String? alertType,
    String? location,
    String? threshold,
    String? severity,
    bool? isActive,
    DateTime? createdAt,
    DateTime? triggeredAt,
    bool? notificationsEnabled,
  }) {
    return WeatherAlertModel(
      id: id ?? this.id,
      alertType: alertType ?? this.alertType,
      location: location ?? this.location,
      threshold: threshold ?? this.threshold,
      severity: severity ?? this.severity,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      triggeredAt: triggeredAt ?? this.triggeredAt,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  String get severityColor {
    switch (severity.toLowerCase()) {
      case 'high':
        return 'FF6B6B';
      case 'moderate':
        return 'FFD93D';
      case 'low':
      default:
        return '6BCB77';
    }
  }

  @override
  String toString() =>
      'WeatherAlert($alertType at $location, severity: $severity)';
}
