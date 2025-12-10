# Weather App - Flutter Application

A comprehensive mobile weather application built with Flutter, featuring real-time weather data from OpenWeatherMap API, state management with Provider, and a modern user interface.

## Features

### Core Features Implemented

1. **Real-Time Weather Display**
   - Current weather information for any city
   - Temperature, humidity, wind speed, visibility, and pressure
   - Weather condition description with detailed metrics
   - Sunrise and sunset times

2. **5-Day Weather Forecast**
   - Hourly forecast data
   - Organized by day
   - Precipitation probability
   - Weather condition icons

3. **Favorite Cities Management**
   - Save and manage favorite cities
   - Quick access to saved locations
   - Remove favorites with ease
   - Local storage using SharedPreferences

4. **City Search**
   - Search for cities worldwide
   - Geocoding API integration
   - Recent searches history
   - Quick city selection

5. **Settings & Customization**
   - Temperature unit conversion (Celsius/Fahrenheit)
   - Theme mode selection (Light/Dark)
   - Notification preferences
   - Application information

### Additional Features

- Location-based weather detection (Geolocator)
- Air quality data (if API subscription allows)
- Offline support with cached weather data
- Responsive UI design following Material Design 3
- State management with Provider pattern

## Project Architecture

### Folder Structure

```
lib/
├── main.dart              # Application entry point
├── models/
│   ├── weather_model.dart
│   ├── forecast_model.dart
│   ├── air_quality_model.dart
│   ├── favorite_city_model.dart
│   └── models.dart        # Export file
├── services/
│   ├── weather_api_service.dart
│   ├── local_storage_service.dart
│   ├── location_service.dart
│   └── services.dart      # Export file
├── providers/
│   ├── weather_provider.dart
│   ├── favorites_provider.dart
│   ├── settings_provider.dart
│   └── providers.dart     # Export file
├── screens/
│   ├── home_screen.dart
│   ├── forecast_screen.dart
│   ├── favorites_screen.dart
│   ├── settings_screen.dart
│   └── search_screen.dart
└── widgets/
    └── weather_widgets.dart

test/
├── models_test.dart
└── providers_test.dart
```

### Architecture Pattern

The application follows **Clean Architecture** with a layered structure:

- **Presentation Layer**: Screens and Widgets
- **Business Logic Layer**: Providers (State Management)
- **Data Layer**: Services (API, Storage, Location)
- **Model Layer**: Data models and entities

## Setup Instructions

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- OpenWeatherMap API Key (free at https://openweathermap.org/api)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd weather_app
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API Key**
   - Open `lib/main.dart`
   - Replace `'YOUR_API_KEY_HERE'` with your OpenWeatherMap API key
   - Or update the `.env` file

4. **Run the application**
   ```bash
   flutter run
   ```

## API Integration

### OpenWeatherMap API Endpoints Used

1. **Current Weather**
   ```
   GET /data/2.5/weather?q={city}&appid={API_KEY}&units=metric
   ```

2. **5-Day Forecast**
   ```
   GET /data/2.5/forecast?q={city}&appid={API_KEY}&units=metric
   ```

3. **Weather by Coordinates**
   ```
   GET /data/2.5/weather?lat={lat}&lon={lon}&appid={API_KEY}&units=metric
   ```

4. **Geocoding (City Search)**
   ```
   GET /geo/1.0/direct?q={query}&limit=5&appid={API_KEY}
   ```

5. **Air Quality (Premium)**
   ```
   GET /air_pollution?lat={lat}&lon={lon}&appid={API_KEY}
   ```

### CRUD Operations

- **Create**: Adding favorite cities (POST-like operation via local storage)
- **Read**: Fetching weather data and retrieving favorites
- **Update**: Updating favorite city preferences
- **Delete**: Removing cities from favorites

## State Management

### Provider Implementation

The application uses **Provider** package for state management:

1. **WeatherProvider**
   - Manages current weather and forecast data
   - Handles API calls and data loading
   - Caches weather data locally

2. **FavoritesProvider**
   - Manages favorite cities list
   - CRUD operations for favorites
   - Persists data using SharedPreferences

3. **SettingsProvider**
   - Manages user preferences
   - Temperature unit conversion
   - Theme customization

## Third-Party Libraries

| Library | Purpose | Version |
|---------|---------|---------|
| **dio** | HTTP client for API calls | ^5.4.0 |
| **provider** | State management | ^6.1.0 |
| **shared_preferences** | Local data persistence | ^2.2.2 |
| **geolocator** | Location services | ^10.1.0 |
| **google_fonts** | Custom fonts | ^6.1.0 |
| **syncfusion_flutter_charts** | Data visualization | ^23.2.36 |
| **intl** | Internationalization | ^0.19.0 |
| **connectivity_plus** | Network status | ^5.0.2 |

## UI/UX Design

### Design Principles

- **Material Design 3**: Modern, clean interface following Google's latest design guidelines
- **Responsive Layout**: Adapts to different screen sizes
- **Color Scheme**: Blue gradients for weather visualization
- **Accessibility**: Clear typography and intuitive navigation

### Screens

1. **Home Screen**
   - Main weather display
   - Quick weather metrics
   - Sunrise/sunset information
   - Pull-to-refresh functionality

2. **Forecast Screen**
   - Grouped forecast by day
   - Hourly weather details
   - Precipitation probability

3. **Favorites Screen**
   - List of saved cities
   - Quick access to weather
   - Add/remove favorites

4. **Search Screen**
   - Global city search
   - Recent searches
   - Add to favorites from search

5. **Settings Screen**
   - Temperature unit toggle
   - Theme mode selection
   - Notification preferences

## Testing

### Unit Tests

```bash
flutter test
```

### Test Coverage

- **Models**: JSON parsing and data conversion
- **Providers**: State management logic
- **Services**: API error handling (mocked)

### Running Specific Tests

```bash
flutter test test/models_test.dart
flutter test test/providers_test.dart
```

## Building for Release

### Android APK

```bash
flutter build apk --release
```

The APK will be generated at:
```
build/app/outputs/flutter-apk/app-release.apk
```

### Web Build

```bash
flutter build web --release
```

## Performance Optimization

1. **Caching Strategy**
   - Weather data cached locally with SharedPreferences
   - Reduces API calls on app startup

2. **Image Optimization**
   - Lazy loading of images
   - Efficient SVG usage

3. **State Management**
   - Provider's change notification system
   - Minimal widget rebuilds

4. **Network**
   - Dio interceptors for request/response logging
   - Timeout configuration

## Error Handling

The application includes comprehensive error handling:

```dart
- Network errors (timeout, connection failed)
- API errors (404 city not found, 401 unauthorized)
- Location permission errors
- Storage operation failures
```

## Known Limitations

1. Free tier OpenWeatherMap API limitations
   - Air quality data requires premium subscription
   - Limited historical data availability

2. Location Services
   - Requires explicit user permission
   - May not work in all regions

## Future Enhancements

1. **Push Notifications**
   - Weather alerts
   - Severe weather warnings

2. **Advanced Features**
   - Weather maps
   - Weather history
   - Multiple language support

3. **UI/UX**
   - More weather condition animations
   - Dark mode refinements
   - Tablet layout support

## Contributing

To contribute to this project:

1. Create a feature branch
2. Make your changes
3. Submit a pull request

## Dependencies

All dependencies are specified in `pubspec.yaml`:

```bash
flutter pub get
```

## Troubleshooting

### API Key Issues

**Problem**: "Invalid API key" error

**Solution**: 
- Verify API key is correctly entered in `main.dart`
- Check API key is active on OpenWeatherMap website
- Ensure free tier API key is used (premium features require paid subscription)

### Location Permission Issues

**Problem**: Location services not working

**Solution**:
- Grant location permission when prompted
- Check app permissions in device settings
- Ensure location services are enabled on device

### Build Issues

**Problem**: Dependency conflicts

**Solution**:
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

## License

This project is developed for educational purposes as part of Mobile Application Development Coursework 1 (Part B).

## Contact & Support

For questions or issues, please refer to the technical documentation or create an issue in the repository.

## Version History

### v1.0.0 (Initial Release)
- Core weather functionality
- Favorites management
- Search functionality
- Settings and customization
- Comprehensive testing

---

**Developed with Flutter** 💙

For more information about Flutter, visit: https://flutter.dev
