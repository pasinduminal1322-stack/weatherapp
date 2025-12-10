import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/models.dart';

void main() {
  group('WeatherModel', () {
    test('WeatherModel.fromJson creates a valid instance', () {
      final json = {
        'name': 'London',
        'main': {
          'temp': 15.5,
          'feels_like': 14.2,
          'temp_min': 12.0,
          'temp_max': 18.0,
          'humidity': 75,
          'pressure': 1013,
        },
        'weather': [
          {'main': 'Clouds', 'description': 'overcast clouds'},
        ],
        'visibility': 10000,
        'wind': {'speed': 5.2, 'deg': 180},
        'clouds': {'all': 90},
        'sys': {'country': 'GB', 'sunrise': 1699000000, 'sunset': 1699040000},
        'coord': {'lat': 51.5074, 'lon': -0.1278},
        'dt': 1699020000,
        'uvi': 2,
      };

      final weather = WeatherModel.fromJson(json);

      expect(weather.cityName, 'London');
      expect(weather.temperature, 15.5);
      expect(weather.humidity, 75);
      expect(weather.mainCondition, 'Clouds');
      expect(weather.windSpeed, 5.2);
      expect(weather.country, 'GB');
    });

    test('WeatherModel.toJson returns correct data', () {
      final weather = WeatherModel(
        id: 'test',
        cityName: 'London',
        temperature: 15.5,
        feelsLike: 14.2,
        tempMin: 12.0,
        tempMax: 18.0,
        humidity: 75,
        pressure: 1013,
        description: 'overcast clouds',
        mainCondition: 'Clouds',
        visibility: 10000,
        windSpeed: 5.2,
        windDegree: 180,
        cloudiness: 90,
        uvIndex: 2,
        timestamp: DateTime(2023, 11, 4),
        country: 'GB',
        latitude: 51.5074,
        longitude: -0.1278,
        sunrise: 1699000000,
        sunset: 1699040000,
      );

      final json = weather.toJson();

      expect(json['name'], 'London');
      expect(json['main']['temp'], 15.5);
      expect(json['main']['humidity'], 75);
      expect(json['sys']['country'], 'GB');
    });
  });

  group('ForecastModel', () {
    test('ForecastModel.fromJson creates a valid instance', () {
      final json = {
        'cod': '200',
        'message': 0,
        'cnt': 40,
        'list': [
          {
            'dt': 1699020000,
            'main': {
              'temp': 15.5,
              'feels_like': 14.2,
              'temp_min': 12.0,
              'temp_max': 18.0,
              'pressure': 1013,
              'humidity': 75,
            },
            'weather': [
              {'main': 'Clouds', 'description': 'overcast clouds'},
            ],
            'clouds': {'all': 90},
            'wind': {'speed': 5.2, 'deg': 180},
            'visibility': 10000,
            'pop': 0.2,
            'sys': {'pod': 'd'},
          },
        ],
        'city': {
          'id': 2643743,
          'name': 'London',
          'country': 'GB',
          'coord': {'lat': 51.5074, 'lon': -0.1278},
          'timezone': 0,
          'sunrise': 1699000000,
          'sunset': 1699040000,
        },
      };

      final forecast = ForecastModel.fromJson(json);

      expect(forecast.cityName, 'London');
      expect(forecast.country, 'GB');
      expect(forecast.list.length, 1);
      expect(forecast.list[0].mainCondition, 'Clouds');
    });
  });

  group('AirQualityModel', () {
    test('AirQualityModel.fromJson creates a valid instance', () {
      final json = {
        'main': {'aqi': 2},
        'components': {
          'co': 123.45,
          'no2': 12.34,
          'o3': 56.78,
          'pm2_5': 9.87,
          'pm10': 15.43,
        },
        'dt': 1699020000,
      };

      final airQuality = AirQualityModel.fromJson(json);

      expect(airQuality.aqi, 2);
      expect(airQuality.aqiLevel, 'Fair');
      expect(airQuality.components['CO'], 123.45);
    });
  });

  group('FavoriteCityModel', () {
    test('FavoriteCityModel.fromJson creates a valid instance', () {
      final json = {
        'id': 'london_1',
        'cityName': 'London',
        'country': 'GB',
        'latitude': 51.5074,
        'longitude': -0.1278,
        'addedDate': '2023-11-04T10:00:00.000Z',
        'isFavorite': true,
      };

      final city = FavoriteCityModel.fromJson(json);

      expect(city.id, 'london_1');
      expect(city.cityName, 'London');
      expect(city.country, 'GB');
      expect(city.isFavorite, true);
    });

    test('FavoriteCityModel.copyWith creates correct copy', () {
      final city = FavoriteCityModel(
        id: 'london_1',
        cityName: 'London',
        country: 'GB',
        latitude: 51.5074,
        longitude: -0.1278,
        addedDate: DateTime.now(),
      );

      final copiedCity = city.copyWith(cityName: 'London Updated');

      expect(copiedCity.id, city.id);
      expect(copiedCity.cityName, 'London Updated');
      expect(copiedCity.country, city.country);
    });
  });
}
