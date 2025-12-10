import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../widgets/weather_widgets.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavorites();
    });
  }

  Future<void> _loadFavorites() async {
    final favoritesProvider = context.read<FavoritesProvider>();
    await favoritesProvider.loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<FavoritesProvider, WeatherProvider>(
      builder: (context, favoritesProvider, weatherProvider, _) {
        if (favoritesProvider.isLoading) {
          return const LoadingWidget(message: 'Loading favorites...');
        }

        if (favoritesProvider.favorites.isEmpty) {
          return const EmptyStateWidget(
            message:
                'No favorite cities added yet\n\nUse search to add favorites',
            icon: Icons.favorite_border,
          );
        }

        return RefreshIndicator(
          onRefresh: _loadFavorites,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favoritesProvider.favorites.length,
            itemBuilder: (context, index) {
              final city = favoritesProvider.favorites[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('${city.cityName}, ${city.country}'),
                  subtitle: Text(
                    'Lat: ${city.latitude.toStringAsFixed(2)}, Lon: ${city.longitude.toStringAsFixed(2)}',
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('Remove'),
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          await favoritesProvider.removeFavorite(city.id);
                          if (mounted) {
                            messenger.clearSnackBars();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${city.cityName} removed from favorites',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  onTap: () async {
                    await weatherProvider.fetchWeatherAndForecast(
                      city.cityName,
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}
