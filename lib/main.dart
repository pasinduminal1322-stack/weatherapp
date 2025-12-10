import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/providers.dart';
import 'services/services.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

const String openweatherApiKey = '79db2fe36fc0bdae29fac8335d273321';

void main() async {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };

  try {
    WidgetsFlutterBinding.ensureInitialized();

    final storageService = LocalStorageService();
    await storageService.init();

    final apiService = WeatherApiService(apiKey: openweatherApiKey);

    final locationService = LocationService();

    runApp(
      MultiProvider(
        providers: [
          Provider<WeatherApiService>(create: (_) => apiService),
          Provider<LocalStorageService>(create: (_) => storageService),
          Provider<LocationService>(create: (_) => locationService),
          ChangeNotifierProvider(
            create: (_) => WeatherProvider(
              apiService: apiService,
              storageService: storageService,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => FavoritesProvider(storageService: storageService),
          ),
          ChangeNotifierProvider(
            create: (_) => SettingsProvider(storageService: storageService),
          ),
          ChangeNotifierProvider(
            create: (_) => AlertsProvider(storageService: storageService),
          ),
        ],
        child: const WeatherApp(),
      ),
    );
  } catch (e) {
    rethrow;
  }
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, _) {
        return MaterialApp(
          title: 'Weather App',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsProvider.themeMode == 'dark'
              ? ThemeMode.dark
              : ThemeMode.light,
          home: const HomeScreen(),
        );
      },
    );
  }
}
