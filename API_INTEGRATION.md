# API Integration Documentation

## OpenWeatherMap API Setup

### Getting Started

1. **Create Account**
   - Visit: https://openweathermap.org
   - Sign up for free account
   - Verify email

2. **Generate API Key**
   - Login to OpenWeatherMap
   - Go to Account → API Keys
   - Copy the default key (or create new one)
   - Key format: 32-character alphanumeric string

3. **Add to Project**
   ```dart
   // In lib/main.dart
   const String OPENWEATHER_API_KEY = 'your_32_character_key_here';
   ```

## API Endpoints Implemented

### 1. Current Weather by City

**Endpoint**: `/data/2.5/weather`

**Request**:
```
GET https://api.openweathermap.org/data/2.5/weather?q=London&appid=YOUR_KEY&units=metric
```

**Response**:
```json
{
  "name": "London",
  "main": {
    "temp": 15.5,
    "feels_like": 14.2,
    "temp_min": 12.0,
    "temp_max": 18.0,
    "humidity": 75,
    "pressure": 1013
  },
  "weather": [
    {
      "main": "Clouds",
      "description": "overcast clouds"
    }
  ],
  "wind": {
    "speed": 5.2,
    "deg": 180
  },
  "visibility": 10000,
  "clouds": {"all": 90},
  "sys": {
    "country": "GB",
    "sunrise": 1699000000,
    "sunset": 1699040000
  },
  "coord": {
    "lat": 51.5074,
    "lon": -0.1278
  }
}
```

**Implementation**:
```dart
Future<WeatherModel> getCurrentWeatherByCity(String cityName) async {
  final response = await _dio.get(
    '/2.5/weather',
    queryParameters: {
      'q': cityName,
      'appid': apiKey,
      'units': 'metric',
    },
  );
  return WeatherModel.fromJson(response.data);
}
```

---

### 2. Weather by Coordinates

**Endpoint**: `/data/2.5/weather`

**Request**:
```
GET https://api.openweathermap.org/data/2.5/weather?lat=51.5074&lon=-0.1278&appid=YOUR_KEY&units=metric
```

**Implementation**:
```dart
Future<WeatherModel> getCurrentWeatherByCoordinates({
  required double latitude,
  required double longitude,
}) async {
  final response = await _dio.get(
    '/2.5/weather',
    queryParameters: {
      'lat': latitude,
      'lon': longitude,
      'appid': apiKey,
      'units': 'metric',
    },
  );
  return WeatherModel.fromJson(response.data);
}
```

---

### 3. 5-Day Weather Forecast

**Endpoint**: `/data/2.5/forecast`

**Request**:
```
GET https://api.openweathermap.org/data/2.5/forecast?q=London&appid=YOUR_KEY&units=metric&cnt=40
```

**Response**: Array of 40 forecast entries (8 per day for 5 days)

```json
{
  "cod": "200",
  "message": 0,
  "cnt": 40,
  "list": [
    {
      "dt": 1699020000,
      "main": {
        "temp": 15.5,
        "feels_like": 14.2,
        ...
      },
      "weather": [...],
      "pop": 0.2,
      ...
    }
    // ... 39 more entries
  ],
  "city": {
    "id": 2643743,
    "name": "London",
    "country": "GB",
    "coord": {...}
  }
}
```

**Implementation**:
```dart
Future<ForecastModel> getForecastByCity(String cityName) async {
  final response = await _dio.get(
    '/2.5/forecast',
    queryParameters: {
      'q': cityName,
      'appid': apiKey,
      'units': 'metric',
      'cnt': 40,
    },
  );
  return ForecastModel.fromJson(response.data);
}
```

---

### 4. City Search (Geocoding)

**Endpoint**: `/geo/1.0/direct`

**Request**:
```
GET https://api.openweathermap.org/geo/1.0/direct?q=London&limit=5&appid=YOUR_KEY
```

**Response**:
```json
[
  {
    "name": "London",
    "lat": 51.5074,
    "lon": -0.1278,
    "country": "GB",
    "state": "England"
  },
  {
    "name": "Londonderry",
    "lat": 55.0064,
    "lon": -7.2903,
    "country": "GB",
    "state": "Northern Ireland"
  }
]
```

**Implementation**:
```dart
Future<List<Map<String, dynamic>>> searchCity(String query) async {
  final response = await _dio.get(
    '/geo/1.0/direct',
    queryParameters: {
      'q': query,
      'limit': 5,
      'appid': apiKey,
    },
  );
  return List<Map<String, dynamic>>.from(response.data);
}
```

---

### 5. Air Quality Data

**Endpoint**: `/air_pollution`

**Request** (Requires premium subscription):
```
GET https://api.openweathermap.org/air_pollution?lat=51.5074&lon=-0.1278&appid=YOUR_KEY
```

**Response**:
```json
{
  "coord": {"lon": -0.1278, "lat": 51.5074},
  "list": [
    {
      "main": {
        "aqi": 2
      },
      "components": {
        "co": 123.45,
        "no2": 12.34,
        "o3": 56.78,
        "pm2_5": 9.87,
        "pm10": 15.43
      },
      "dt": 1699020000
    }
  ]
}
```

**AQI Levels**:
- 1: Good
- 2: Fair
- 3: Moderate
- 4: Poor
- 5: Very Poor

---

## CRUD Operations Demonstration

### CREATE: Add Favorite City

```dart
Future<void> addFavorite(FavoriteCityModel city) async {
  await storageService.saveFavoriteCity(city);
  favorites.add(city);
  notifyListeners();
}
```

**In App**:
1. User searches for city
2. User taps heart icon
3. City is saved to favorites (local storage)
4. Favorite appears in Favorites screen

---

### READ: Fetch Weather Data

```dart
Future<void> fetchWeatherByCity(String cityName) async {
  final weather = await apiService.getCurrentWeatherByCity(cityName);
  currentWeather = weather;
  await storageService.cacheLastWeather(weather);
  notifyListeners();
}
```

**In App**:
1. User enters city name
2. App fetches weather from API
3. Data displayed on Home screen
4. Data cached for offline use

---

### UPDATE: Update Favorite City

```dart
Future<void> updateFavorite(FavoriteCityModel city) async {
  await storageService.saveFavoriteCity(city);
  final index = favorites.indexWhere((c) => c.id == city.id);
  if (index != -1) {
    favorites[index] = city;
  }
  notifyListeners();
}
```

---

### DELETE: Remove Favorite City

```dart
Future<void> removeFavorite(String cityId) async {
  await storageService.removeFavoriteCity(cityId);
  favorites.removeWhere((c) => c.id == cityId);
  notifyListeners();
}
```

**In App**:
1. User opens Favorites screen
2. User taps remove button
3. City deleted from favorites (local storage)
4. UI updates to remove city

---

## Error Handling

### Network Errors

```dart
DioException catch (e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
      throw 'Connection timeout. Please check your internet connection.';
    case DioExceptionType.badResponse:
      if (e.response?.statusCode == 404) {
        throw 'City not found. Please try a different city name.';
      }
      throw 'Error: ${e.response?.statusCode}';
    default:
      throw 'An unknown error occurred.';
  }
}
```

### Handled Scenarios
- City not found (404)
- Invalid API key (401)
- Network timeout (30 seconds)
- No internet connection
- Malformed API response

---

## API Best Practices

1. **Cache Weather Data**
   - Cache expires after 10 minutes
   - Reduces API calls
   - Saves bandwidth

2. **Recent Searches**
   - Store last 10 searches locally
   - Quick access to frequently searched cities

3. **Error Recovery**
   - Show cached data on network error
   - Allow manual refresh
   - Graceful fallbacks

4. **Rate Limiting**
   - Free tier: 60 calls/min
   - Implement efficient caching
   - Avoid duplicate requests

---

## API Call Examples

### Example 1: Search and View Weather

```dart
// 1. Search for city
List<Map> results = await apiService.searchCity('London');

// 2. Select city from results
String cityName = results[0]['name']; // "London"
double lat = results[0]['lat'];
double lon = results[0]['lon'];

// 3. Fetch weather
WeatherModel weather = await apiService.getCurrentWeatherByCity(cityName);

// 4. Display weather
print('${weather.cityName}: ${weather.temperature}°C');
// Output: London: 15.5°C
```

### Example 2: Get Forecast

```dart
// Fetch forecast
ForecastModel forecast = await apiService.getForecastByCity('London');

// Group by day and display
for (var item in forecast.list) {
  print('${item.dateTime}: ${item.temp}°C - ${item.description}');
}
```

### Example 3: Location-Based Weather

```dart
// Get current location
Position position = await locationService.getCurrentLocation();

// Fetch weather for location
WeatherModel weather = await apiService.getCurrentWeatherByCoordinates(
  latitude: position.latitude,
  longitude: position.longitude,
);
```

---

## Testing API Integration

```bash
# Run tests
flutter test

# Test with verbose output
flutter test -v

# Test specific file
flutter test test/models_test.dart
```

---

## API Limitations & Quotas

### Free Tier
- 1,000 API calls per day
- 60 API calls per minute
- 5-day forecast available
- Air quality requires premium

### Rate Limiting
- Implement local caching
- Reuse forecast data
- Combine requests where possible

---

## Troubleshooting API Issues

| Issue | Solution |
|-------|----------|
| 401 Unauthorized | Check API key format, verify key is active |
| 404 City Not Found | Verify city name spelling, try different format |
| 429 Too Many Requests | Wait, reduce request frequency, cache data |
| Timeout | Check internet connection, increase timeout duration |
| Invalid JSON | Verify API response format, check units parameter |

---

## Additional Resources

- OpenWeatherMap API Docs: https://openweathermap.org/api
- Weather Data Units: https://openweathermap.org/api#units
- Troubleshooting: https://openweathermap.org/faq
- Support: https://openweathermap.org/appid

---

**Status**: ✅ API Integration Complete
**Version**: 1.0.0
**Last Updated**: November 2024
