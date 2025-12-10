class ForecastModel {
  final String cityName;
  final String country;
  final List<ForecastWeather> list;
  final int cod;
  final String message;
  final int cnt;

  ForecastModel({
    required this.cityName,
    required this.country,
    required this.list,
    required this.cod,
    required this.message,
    required this.cnt,
  });

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    var forecastList = (json['list'] as List<dynamic>)
        .map((item) => ForecastWeather.fromJson(item as Map<String, dynamic>))
        .toList();

    return ForecastModel(
      cityName: json['city']['name'] ?? 'Unknown',
      country: json['city']['country'] ?? 'Unknown',
      list: forecastList,
      cod: int.tryParse(json['cod'].toString()) ?? 0,
      message: json['message']?.toString() ?? '',
      cnt: json['cnt'] ?? 0,
    );
  }
}

class ForecastWeather {
  final int dt;
  final double temp;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int pressure;
  final int humidity;
  final String mainCondition;
  final String description;
  final int cloudiness;
  final double windSpeed;
  final int windDegree;
  final int visibility;
  final double? rainVolume;
  final int? snowVolume;
  final double pop; // Probability of Precipitation
  final String? sys;

  ForecastWeather({
    required this.dt,
    required this.temp,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
    required this.mainCondition,
    required this.description,
    required this.cloudiness,
    required this.windSpeed,
    required this.windDegree,
    required this.visibility,
    this.rainVolume,
    this.snowVolume,
    required this.pop,
    this.sys,
  });

  factory ForecastWeather.fromJson(Map<String, dynamic> json) {
    return ForecastWeather(
      dt: json['dt'] ?? 0,
      temp: (json['main']['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (json['main']['feels_like'] as num?)?.toDouble() ?? 0.0,
      tempMin: (json['main']['temp_min'] as num?)?.toDouble() ?? 0.0,
      tempMax: (json['main']['temp_max'] as num?)?.toDouble() ?? 0.0,
      pressure: json['main']['pressure'] ?? 0,
      humidity: json['main']['humidity'] ?? 0,
      mainCondition: json['weather'][0]['main'] ?? 'Unknown',
      description: json['weather'][0]['description'] ?? 'Unknown',
      cloudiness: json['clouds']['all'] ?? 0,
      windSpeed: (json['wind']['speed'] as num?)?.toDouble() ?? 0.0,
      windDegree: json['wind']['deg'] ?? 0,
      visibility: json['visibility'] ?? 0,
      rainVolume: json['rain']?['3h']?.toDouble(),
      snowVolume: json['snow']?['3h']?.toInt(),
      pop: (json['pop'] as num?)?.toDouble() ?? 0.0,
      sys: json['sys']?['pod'],
    );
  }

  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(dt * 1000);
}
