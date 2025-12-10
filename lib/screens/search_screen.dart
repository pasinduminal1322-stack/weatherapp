import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/weather_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
  }

  Future<void> _loadRecentSearches() async {
    final storageService = context.read<LocalStorageService>();
    final recent = await storageService.getRecentSearches();
    setState(() {
      _recentSearches = recent;
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final apiService = context.read<WeatherApiService>();
      final results = await apiService.searchCity(query);
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _selectCity(String cityName, double lat, double lon) async {
    final weatherProvider = context.read<WeatherProvider>();
    final storageService = context.read<LocalStorageService>();

    // Fetch weather
    await weatherProvider.fetchWeatherAndForecast(cityName);

    // Save to recent searches
    await storageService.saveRecentSearch(cityName);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  void _addToFavorites(String cityName, double lat, double lon) {
    final favoritesProvider = context.read<FavoritesProvider>();

    final city = FavoriteCityModel(
      id: '${cityName}_${DateTime.now().millisecondsSinceEpoch}',
      cityName: cityName,
      country: '',
      latitude: lat,
      longitude: lon,
      addedDate: DateTime.now(),
    );

    if (mounted) {
      favoritesProvider.addFavorite(city).then((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$cityName added to favorites')),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Cities')),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _performSearch,
              decoration: InputDecoration(
                hintText: 'Search for a city...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchResults = [];
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Content
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_searchController.text.isEmpty) {
      // Show recent searches
      if (_recentSearches.isEmpty) {
        return const Center(child: Text('Enter a city name to search'));
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Recent Searches',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: _recentSearches.take(5).map((search) {
              return ActionChip(
                label: Text(search),
                onPressed: () {
                  _searchController.text = search;
                  _performSearch(search);
                },
              );
            }).toList(),
          ),
        ],
      );
    }

    if (_isSearching) {
      return const LoadingWidget(message: 'Searching...');
    }

    if (_searchResults.isEmpty) {
      return const EmptyStateWidget(
        message: 'No cities found\n\nTry a different search term',
        icon: Icons.location_off,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final result = _searchResults[index];
        final cityName = result['name'] ?? 'Unknown';
        final state = result['state'] ?? '';
        final country = result['country'] ?? 'Unknown';
        final lat = (result['lat'] as num).toDouble();
        final lon = (result['lon'] as num).toDouble();

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(cityName),
            subtitle: Text(state.isNotEmpty ? '$state, $country' : country),
            trailing: IconButton(
              icon: const Icon(Icons.favorite_border),
              onPressed: () {
                _addToFavorites(cityName, lat, lon);
              },
            ),
            onTap: () {
              _selectCity(cityName, lat, lon);
            },
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
