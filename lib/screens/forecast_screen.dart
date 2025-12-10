import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../widgets/weather_widgets.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadForecast();
    });
  }

  Future<void> _loadForecast() async {
    final weatherProvider = context.read<WeatherProvider>();
    if (weatherProvider.currentWeather != null) {
      await weatherProvider.fetchForecastByCity(weatherProvider.selectedCity);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, weatherProvider, _) {
        if (weatherProvider.isLoading && weatherProvider.forecast == null) {
          return const LoadingWidget(message: 'Loading forecast...');
        }

        if (weatherProvider.error != null && weatherProvider.forecast == null) {
          return EmptyStateWidget(
            message: weatherProvider.error ?? 'Error loading forecast',
            onRetry: _loadForecast,
          );
        }

        if (weatherProvider.forecast == null) {
          return EmptyStateWidget(
            message: 'No forecast data available',
            onRetry: _loadForecast,
          );
        }

        final forecast = weatherProvider.forecast!;
        final settingsProvider = context.read<SettingsProvider>();

        // Group forecast by day
        final groupedByDay = <String, List<dynamic>>{};
        for (var item in forecast.list) {
          final dayKey = DateFormat('EEE, MMM d').format(item.dateTime);
          if (!groupedByDay.containsKey(dayKey)) {
            groupedByDay[dayKey] = [];
          }
          groupedByDay[dayKey]!.add(item);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: groupedByDay.length,
          itemBuilder: (context, index) {
            final dayKey = groupedByDay.keys.toList()[index];
            final dayForecasts = groupedByDay[dayKey]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dayKey, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                SizedBox(
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: dayForecasts.length,
                    itemBuilder: (context, forecastIndex) {
                      final forecast = dayForecasts[forecastIndex];
                      final temp = settingsProvider.convertTemperature(
                        forecast.temp,
                      );
                      final time = DateFormat(
                        'HH:mm',
                      ).format(forecast.dateTime);

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: SizedBox(
                          width: 100,
                          child: ForecastCard(
                            time: time,
                            temperature: temp,
                            condition: forecast.mainCondition,
                            probability: forecast.pop,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],
            );
          },
        );
      },
    );
  }
}
