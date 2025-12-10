import 'package:flutter/material.dart';
import 'dart:math' as math;

class WeatherUtils {
  static String formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  static String formatDate(DateTime date) {
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static IconData getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return Icons.wb_sunny;
      case 'clouds':
        return Icons.wb_cloudy;
      case 'rain':
        return Icons.grain;
      case 'drizzle':
        return Icons.water_drop;
      case 'thunderstorm':
        return Icons.flash_on;
      case 'snow':
        return Icons.ac_unit;
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
      case 'sand':
      case 'ash':
      case 'squall':
      case 'tornado':
        return Icons.cloud;
      default:
        return Icons.cloud_queue;
    }
  }

  static Color getWeatherColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return Colors.amber;
      case 'clouds':
        return Colors.grey;
      case 'rain':
        return Colors.blue;
      case 'drizzle':
        return Colors.blueGrey;
      case 'thunderstorm':
        return Colors.deepPurple;
      case 'snow':
        return Colors.cyan;
      default:
        return Colors.grey;
    }
  }

  static Color getAQIColor(int aqi) {
    switch (aqi) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.yellow;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.red;
      case 5:
        return Colors.red.shade900;
      default:
        return Colors.grey;
    }
  }

  static String getAQIDescription(int aqi) {
    switch (aqi) {
      case 1:
        return 'Good';
      case 2:
        return 'Fair';
      case 3:
        return 'Moderate';
      case 4:
        return 'Poor';
      case 5:
        return 'Very Poor';
      default:
        return 'Unknown';
    }
  }

  static String getFeelsLikeDescription(double temp) {
    if (temp < -10) return 'Extremely Cold';
    if (temp < 0) return 'Freezing';
    if (temp < 10) return 'Cold';
    if (temp < 20) return 'Cool';
    if (temp < 25) return 'Comfortable';
    if (temp < 35) return 'Warm';
    return 'Hot';
  }

  static String getWindDescription(double windSpeed) {
    if (windSpeed < 1) return 'Calm';
    if (windSpeed < 5) return 'Light Breeze';
    if (windSpeed < 10) return 'Moderate Wind';
    if (windSpeed < 15) return 'Fresh Wind';
    if (windSpeed < 20) return 'Strong Wind';
    return 'Very Strong Wind';
  }

  static String getHumidityDescription(int humidity) {
    if (humidity < 30) return 'Dry';
    if (humidity < 60) return 'Comfortable';
    if (humidity < 80) return 'Humid';
    return 'Very Humid';
  }

  static String getUVIndexDescription(int uvIndex) {
    if (uvIndex < 3) return 'Low';
    if (uvIndex < 6) return 'Moderate';
    if (uvIndex < 8) return 'High';
    if (uvIndex < 11) return 'Very High';
    return 'Extreme';
  }

  static String getVisibilityDescription(int visibility) {
    final km = visibility / 1000;
    if (km < 1) return 'Very Poor';
    if (km < 5) return 'Poor';
    if (km < 10) return 'Moderate';
    if (km < 20) return 'Good';
    return 'Excellent';
  }

  static double calculateWindChill(double temp, double windSpeed) {
    if (temp >= 10.0 || windSpeed < 4.8) {
      return temp;
    }
    final v016 = pow(windSpeed, 0.16);
    return 13.12 + (0.6215 * temp) - (11.37 * v016) + (0.3965 * temp * v016);
  }

  static double calculateDewPoint(double temp, int humidity) {
    final a = (humidity / 100) * exp((b * temp) / (c + temp));
    return (c * ln(a)) / (b - ln(a));
  }

  static const double b = 17.62;
  static const double c = 243.12;

  static double exp(double x) => math.exp(x);
  static double ln(double x) => math.log(x);
  static double pow(double base, double exponent) =>
      math.pow(base, exponent).toDouble();
}

class WeatherConstants {
  static const String appName = 'Weather App';
  static const String appVersion = '1.0.0';

  static const String openWeatherMapBaseUrl = 'https://api.openweathermap.org';
  static const int apiTimeout = 30;

  static const int weatherCacheDuration = 600;
  static const int forecastCacheDuration = 3600;

  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;

  static const String celsiusUnit = '°C';
  static const String fahrenheitUnit = '°F';

  static const String lightTheme = 'light';
  static const String darkTheme = 'dark';

  static const String temperatureUnitKey = 'temperature_unit';
  static const String themeKey = 'theme_mode';
  static const String notificationsKey = 'notifications_enabled';
}
