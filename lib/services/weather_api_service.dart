import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

class WeatherApiService {
  static const String baseUrl = 'https://api.openweathermap.org/data';
  static const String weatherApiVersion = '2.5';
  static const String pollutionApiVersion = '1.0';

  final String apiKey;
  late Dio _dio;

  WeatherApiService({required this.apiKey}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        contentType: 'application/json',
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            print('Request: ${options.path}');
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          if (kDebugMode) {
            print('Error: ${e.message}');
          }
          return handler.next(e);
        },
      ),
    );
  }

  Future<WeatherModel> getCurrentWeatherByCity(String cityName) async {
    try {
      final response = await _dio.get(
        '/$weatherApiVersion/weather',
        queryParameters: {'q': cityName, 'appid': apiKey, 'units': 'metric'},
      );

      return WeatherModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleException(e);
    }
  }

  Future<WeatherModel> getCurrentWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get(
        '/$weatherApiVersion/weather',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': apiKey,
          'units': 'metric',
        },
      );

      return WeatherModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleException(e);
    }
  }

  Future<ForecastModel> getForecastByCity(String cityName) async {
    try {
      final response = await _dio.get(
        '/$weatherApiVersion/forecast',
        queryParameters: {
          'q': cityName,
          'appid': apiKey,
          'units': 'metric',
          'cnt': 40,
        },
      );

      return ForecastModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleException(e);
    }
  }

  Future<ForecastModel> getForecastByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get(
        '/$weatherApiVersion/forecast',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': apiKey,
          'units': 'metric',
          'cnt': 40,
        },
      );

      return ForecastModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleException(e);
    }
  }

  Future<AirQualityModel> getAirQuality({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get(
        'https://api.openweathermap.org/air_pollution',
        queryParameters: {'lat': latitude, 'lon': longitude, 'appid': apiKey},
      );

      if (response.data['list'].isNotEmpty) {
        return AirQualityModel.fromJson(response.data['list'][0]);
      }
      throw Exception('No air quality data available');
    } on DioException catch (e) {
      throw _handleException(e);
    }
  }

  Future<List<Map<String, dynamic>>> searchCity(String query) async {
    try {
      final response = await _dio.get(
        'https://api.openweathermap.org/geo/$pollutionApiVersion/direct',
        queryParameters: {'q': query, 'limit': 5, 'appid': apiKey},
      );

      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } on DioException catch (e) {
      throw _handleException(e);
    }
  }

  Future<List<dynamic>> getWeatherAlerts({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get(
        '/$weatherApiVersion/onecall',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': apiKey,
          'units': 'metric',
          'exclude': 'minutely,hourly,daily',
        },
      );

      return response.data['alerts'] ?? [];
    } on DioException catch (e) {
      throw _handleException(e);
    }
  }

  String _handleException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout. Please try again.';
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 404) {
          return 'City not found. Please try a different city name.';
        } else if (e.response?.statusCode == 401) {
          return 'Invalid API key. Please check your configuration.';
        }
        return 'Error: ${e.response?.statusCode} - ${e.response?.statusMessage}';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.unknown:
      default:
        return e.message ?? 'An unknown error occurred.';
    }
  }
}
