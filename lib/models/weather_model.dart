class WeatherModel {
  final String id;
  final String cityName;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final int pressure;
  final String description;
  final String mainCondition;
  final int visibility;
  final double windSpeed;
  final int windDegree;
  final double? rainVolume;
  final double cloudiness;
  final int uvIndex;
  final DateTime timestamp;
  final String country;
  final double latitude;
  final double longitude;
  final int sunrise;
  final int sunset;

  WeatherModel({
    required this.id,
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.description,
    required this.mainCondition,
    required this.visibility,
    required this.windSpeed,
    required this.windDegree,
    this.rainVolume,
    required this.cloudiness,
    required this.uvIndex,
    required this.timestamp,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.sunrise,
    required this.sunset,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      id: json['sys']['country'] ?? 'Unknown',
      cityName: json['name'] ?? 'Unknown',
      temperature: (json['main']['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (json['main']['feels_like'] as num?)?.toDouble() ?? 0.0,
      tempMin: (json['main']['temp_min'] as num?)?.toDouble() ?? 0.0,
      tempMax: (json['main']['temp_max'] as num?)?.toDouble() ?? 0.0,
      humidity: json['main']['humidity'] ?? 0,
      pressure: json['main']['pressure'] ?? 0,
      description: json['weather'][0]['description'] ?? 'Unknown',
      mainCondition: json['weather'][0]['main'] ?? 'Unknown',
      visibility: json['visibility'] ?? 0,
      windSpeed: (json['wind']['speed'] as num?)?.toDouble() ?? 0.0,
      windDegree: json['wind']['deg'] ?? 0,
      rainVolume: json['rain']?['1h']?.toDouble(),
      cloudiness: (json['clouds']['all'] as num?)?.toDouble() ?? 0.0,
      uvIndex: json['uvi']?.toInt() ?? 0,
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (json['dt'] as int?) ?? 0 * 1000,
      ),
      country: json['sys']['country'] ?? 'Unknown',
      latitude: (json['coord']['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['coord']['lon'] as num?)?.toDouble() ?? 0.0,
      sunrise: json['sys']['sunrise'] ?? 0,
      sunset: json['sys']['sunset'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': cityName,
      'main': {
        'temp': temperature,
        'feels_like': feelsLike,
        'temp_min': tempMin,
        'temp_max': tempMax,
        'humidity': humidity,
        'pressure': pressure,
      },
      'weather': [
        {'main': mainCondition, 'description': description},
      ],
      'visibility': visibility,
      'wind': {'speed': windSpeed, 'deg': windDegree},
      'clouds': {'all': cloudiness},
      'sys': {'country': country, 'sunrise': sunrise, 'sunset': sunset},
      'coord': {'lat': latitude, 'lon': longitude},
      'dt': timestamp.millisecondsSinceEpoch ~/ 1000,
    };
  }

  @override
  String toString() {
    return 'WeatherModel(cityName: $cityName, temperature: $temperature, description: $description)';
  }
}
