import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../widgets/weather_widgets.dart';
import 'search_screen.dart';
import 'forecast_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';
import 'alerts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    try {
      // Load cached weather
      final weatherProvider = context.read<WeatherProvider>();
      final favoritesProvider = context.read<FavoritesProvider>();

      await weatherProvider.loadCachedWeather();
      await favoritesProvider.loadFavorites();

      // DON'T fetch weather automatically - let user manually load it
      // This prevents crashes on startup due to API issues
    } catch (e) {
      // Handle error silently - show error state in UI
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SearchScreen()));
            },
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.cloud), label: 'Forecast'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const _HomeTab();
      case 1:
        return const ForecastScreen();
      case 2:
        return const FavoritesScreen();
      case 3:
        return const AlertsScreen();
      case 4:
        return const SettingsScreen();
      default:
        return const _HomeTab();
    }
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, weatherProvider, _) {
        if (weatherProvider.isLoading &&
            weatherProvider.currentWeather == null) {
          return const LoadingWidget(message: 'Fetching weather data...');
        }

        if (weatherProvider.error != null &&
            weatherProvider.currentWeather == null) {
          return EmptyStateWidget(
            message: weatherProvider.error ?? 'Error loading weather',
            onRetry: () {
              weatherProvider.fetchWeatherAndForecast('London');
            },
          );
        }

        if (weatherProvider.currentWeather == null) {
          return EmptyStateWidget(
            message: 'No weather data available. Tap below to load weather.',
            onRetry: () {
              weatherProvider.fetchWeatherAndForecast('London');
            },
          );
        }

        final weather = weatherProvider.currentWeather!;
        final settingsProvider = context.read<SettingsProvider>();
        final temperature = settingsProvider.convertTemperature(
          weather.temperature,
        );

        return RefreshIndicator(
          onRefresh: () => weatherProvider.refreshWeather(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // City Header
              Column(
                children: [
                  Text(
                    '${weather.cityName}, ${weather.country}',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    _formatDate(weather.timestamp),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Weather Card
              WeatherCard(
                temperature: temperature,
                condition: weather.description,
                humidity: weather.humidity,
                windSpeed: weather.windSpeed,
                visibility: weather.visibility,
                pressure: weather.pressure,
              ),
              const SizedBox(height: 20),

              // Additional Details
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildDetailCard(
                    'Feels Like',
                    '${settingsProvider.convertTemperature(weather.feelsLike).toStringAsFixed(1)}${settingsProvider.getTemperatureSymbol()}',
                    Icons.thermostat,
                  ),
                  _buildDetailCard(
                    'Max/Min',
                    '${settingsProvider.convertTemperature(weather.tempMax).toStringAsFixed(1)}°/${settingsProvider.convertTemperature(weather.tempMin).toStringAsFixed(1)}°',
                    Icons.trending_up,
                  ),
                  _buildDetailCard(
                    'Wind Direction',
                    '${weather.windDegree}°',
                    Icons.explore,
                  ),
                  _buildDetailCard(
                    'Cloudiness',
                    '${weather.cloudiness.toStringAsFixed(0)}%',
                    Icons.cloud,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Sunrise/Sunset
              Container(
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.orange.shade300),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Icon(Icons.wb_sunny, color: Colors.orange.shade600),
                        const SizedBox(height: 8),
                        Text(
                          'Sunrise',
                          style: TextStyle(color: Colors.orange.shade600),
                        ),
                        Text(
                          _formatTime(weather.sunrise),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Icon(Icons.nights_stay, color: Colors.orange.shade600),
                        const SizedBox(height: 8),
                        Text(
                          'Sunset',
                          style: TextStyle(color: Colors.orange.shade600),
                        ),
                        Text(
                          _formatTime(weather.sunset),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailCard(String label, String value, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: Colors.blue),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
      'Dec',
    ];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
