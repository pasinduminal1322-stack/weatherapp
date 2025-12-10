class AirQualityModel {
  final double aqi;
  final Map<String, double> components;
  final int dt;

  AirQualityModel({
    required this.aqi,
    required this.components,
    required this.dt,
  });

  factory AirQualityModel.fromJson(Map<String, dynamic> json) {
    return AirQualityModel(
      aqi: (json['main']['aqi'] as num?)?.toDouble() ?? 0.0,
      components: {
        'CO': (json['components']['co'] as num?)?.toDouble() ?? 0.0,
        'NO2': (json['components']['no2'] as num?)?.toDouble() ?? 0.0,
        'O3': (json['components']['o3'] as num?)?.toDouble() ?? 0.0,
        'PM2.5': (json['components']['pm2_5'] as num?)?.toDouble() ?? 0.0,
        'PM10': (json['components']['pm10'] as num?)?.toDouble() ?? 0.0,
      },
      dt: json['dt'] ?? 0,
    );
  }

  String get aqiLevel {
    if (aqi <= 1) return 'Good';
    if (aqi <= 2) return 'Fair';
    if (aqi <= 3) return 'Moderate';
    if (aqi <= 4) return 'Poor';
    return 'Very Poor';
  }
}
