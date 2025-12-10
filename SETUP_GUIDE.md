# Weather App - Implementation Guide

## Setup Steps

### 1. Get OpenWeatherMap API Key

1. Visit https://openweathermap.org/api
2. Sign up for a free account
3. Generate an API key from the dashboard
4. Copy your API key (approximately 32 characters)

### 2. Configure Flutter Project

```bash
# Navigate to project directory
cd weather_app

# Get all dependencies
flutter pub get

# Generate code (for Hive and other generators, if needed)
flutter pub run build_runner build
```

### 3. Add API Key to Project

**Option A: Direct in Code (Not Recommended for Production)**
```dart
// In lib/main.dart
const String OPENWEATHER_API_KEY = 'your_api_key_here';
```

**Option B: Environment Variables (Recommended)**
```
# In .env file
OPENWEATHER_API_KEY=your_api_key_here
```

Then load in main.dart:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load();
  String apiKey = dotenv.env['OPENWEATHER_API_KEY'] ?? '';
}
```

### 4. Run the Application

```bash
# Run on Android
flutter run

# Run on specific device
flutter run -d <device_id>

# Run in debug mode
flutter run -d chrome

# Run with verbose output
flutter run -v
```

## Project Structure Explanation

### Models (lib/models/)
- **weather_model.dart**: Represents current weather data from API
- **forecast_model.dart**: 5-day forecast data structure
- **air_quality_model.dart**: Air quality index data
- **favorite_city_model.dart**: Favorite cities for user

### Services (lib/services/)
- **weather_api_service.dart**: Handles all API calls to OpenWeatherMap
  - Current weather by city/coordinates
  - Forecast data
  - City search
  - Air quality
  
- **local_storage_service.dart**: Manages local data persistence
  - Save/retrieve favorites
  - Recent searches
  - Settings
  - Cached weather data

- **location_service.dart**: Integrates with device location services
  - Get current location
  - Request permissions
  - Stream location updates

### Providers (lib/providers/)
- **weather_provider.dart**: State management for weather data
  - Manages current weather and forecast
  - Handles loading and error states
  - Caches data locally

- **favorites_provider.dart**: State management for favorite cities
  - Add/remove favorites
  - Check if city is favorite
  - Retrieve all favorites

- **settings_provider.dart**: User preferences
  - Temperature unit conversion
  - Theme selection
  - Notification settings

### Screens (lib/screens/)
- **home_screen.dart**: Main weather display with bottom navigation
- **forecast_screen.dart**: 5-day forecast view
- **favorites_screen.dart**: Saved cities management
- **settings_screen.dart**: App configuration
- **search_screen.dart**: City search functionality

### Widgets (lib/widgets/)
- **weather_widgets.dart**: Reusable UI components
  - WeatherCard
  - ForecastCard
  - CityCard
  - LoadingWidget
  - EmptyStateWidget

## API Integration Details

### Authentication
All API calls use the API key parameter:
```
?appid=YOUR_API_KEY&units=metric
```

### Required Parameters
- **q**: Query (city name)
- **lat/lon**: Coordinates
- **appid**: API key
- **units**: Metric (Celsius) or Imperial (Fahrenheit)

### Example API Call Flow
```
1. User enters city name
2. SearchScreen calls WeatherApiService.searchCity()
3. API returns list of matching cities
4. User selects city
5. WeatherProvider calls fetchWeatherAndForecast()
6. API returns current weather + forecast
7. Data cached and displayed on HomeScreen
```

## State Management Flow

### How Provider Works in This App

```
UI (Screens) 
    ↓
    └→ Consumer<WeatherProvider>
            ↓
            Reads weather data
            ↓
            Triggers methods like fetchWeatherByCity()
                    ↓
                    WeatherProvider.fetchWeatherByCity()
                    ↓
                    Calls WeatherApiService
                    ↓
                    API Response → Model
                    ↓
                    notifyListeners() → UI Updates
                    ↓
                    Optional: Cache with LocalStorageService
```

## Testing the Application

### Manual Testing Checklist

- [ ] **Search Functionality**
  - [ ] Search for existing city (e.g., "London")
  - [ ] Search for non-existent city (error handling)
  - [ ] Recent searches appear correctly

- [ ] **Weather Display**
  - [ ] Current weather shows correct temperature
  - [ ] All weather metrics display
  - [ ] Sunrise/sunset times are accurate

- [ ] **Forecast**
  - [ ] 5-day forecast loads
  - [ ] Hourly breakdown is visible
  - [ ] Dates are formatted correctly

- [ ] **Favorites**
  - [ ] Can add city to favorites
  - [ ] Favorites persist after app restart
  - [ ] Can remove from favorites

- [ ] **Settings**
  - [ ] Temperature conversion works (C to F)
  - [ ] Theme changes apply
  - [ ] Notification toggle works

- [ ] **Error Handling**
  - [ ] Handle network errors gracefully
  - [ ] Display appropriate error messages
  - [ ] Retry functionality works

### Running Unit Tests
```bash
flutter test
```

### Coverage Report
```bash
flutter test --coverage
```

## Building for Release

### Android APK
```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (Play Store)
```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### iOS App
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## Troubleshooting

### Common Issues and Solutions

**Issue**: API returns 401 Unauthorized
- Solution: Verify API key is correct and active

**Issue**: Forecast screen shows no data
- Solution: Ensure city is valid and try refresh

**Issue**: Location permission denied
- Solution: Grant permission in device settings → Apps → Permissions

**Issue**: App crashes on startup
- Solution: Check API key configuration in main.dart

**Issue**: Hot reload not working
- Solution: Run `flutter clean` then `flutter run`

## Performance Tips

1. **Minimize API Calls**
   - Data is cached for 10 minutes
   - Use refresh indicator for manual updates

2. **Optimize UI Rendering**
   - Use ListView for scrollable content
   - Use Consumer for selective rebuilds

3. **Network Optimization**
   - Set appropriate timeouts (30 seconds)
   - Use Dio interceptors for logging

## Security Considerations

1. **API Key Protection**
   - Never commit API key to version control
   - Use environment variables or secure storage
   - Consider backend proxy for production

2. **User Data**
   - Favorite cities stored locally only
   - No user authentication required
   - Settings stored in SharedPreferences

## Dependencies Used

| Package | Purpose | License |
|---------|---------|---------|
| flutter | UI framework | BSD |
| provider | State management | MIT |
| dio | HTTP client | MIT |
| geolocator | Location services | MIT |
| shared_preferences | Local storage | BSD |
| intl | Formatting | BSD |
| google_fonts | Custom fonts | OFL |
| syncfusion_flutter_charts | Charts | Syncfusion |

## Next Steps for Deployment

1. Generate API key from OpenWeatherMap
2. Update API key in main.dart
3. Test all features thoroughly
4. Build release APK
5. Create GitHub repository
6. Write technical documentation (PDF)
7. Record demo video
8. Submit all deliverables

## Additional Resources

- **Flutter Documentation**: https://flutter.dev/docs
- **Provider Documentation**: https://pub.dev/packages/provider
- **OpenWeatherMap API**: https://openweathermap.org/api
- **Material Design**: https://material.io

---

For more information or issues, refer to the README.md file or check the technical documentation.
