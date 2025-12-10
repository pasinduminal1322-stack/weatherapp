import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Temperature Unit
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Temperature Unit',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          settingsProvider.setTemperatureUnit('C');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              settingsProvider.temperatureUnit == 'C'
                                  ? Colors.blue
                                  : Colors.grey[300],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          'Celsius (°C)',
                          style: TextStyle(
                            color: settingsProvider.temperatureUnit == 'C'
                                ? Colors.white
                                : Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Theme Mode
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Theme Mode',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              settingsProvider.setThemeMode('light');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  settingsProvider.themeMode == 'light'
                                      ? Colors.blue
                                      : Colors.grey[300],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(
                              'Light',
                              style: TextStyle(
                                color: settingsProvider.themeMode == 'light'
                                    ? Colors.white
                                    : Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              settingsProvider.setThemeMode('dark');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  settingsProvider.themeMode == 'dark'
                                      ? Colors.blue
                                      : Colors.grey[300],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(
                              'Dark',
                              style: TextStyle(
                                color: settingsProvider.themeMode == 'dark'
                                    ? Colors.white
                                    : Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notifications
            Card(
              child: SwitchListTile(
                title: const Text('Enable Notifications'),
                subtitle: const Text('Receive weather alerts and updates'),
                value: settingsProvider.notificationsEnabled,
                onChanged: (value) {
                  settingsProvider.setNotifications(value);
                },
              ),
            ),
            const SizedBox(height: 16),

            // About
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'About',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Weather App v1.0.0'),
                    const SizedBox(height: 8),
                    const Text('Powered by OpenWeatherMap API'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('About Weather App'),
                            content: const Text(
                              'A comprehensive weather application built with Flutter.\n\n'
                              'Features:\n'
                              '• Real-time weather data\n'
                              '• 5-day forecast\n'
                              '• Favorite cities\n'
                              '• Temperature unit conversion\n'
                              '• Theme customization\n\n'
                              'Data provided by OpenWeatherMap',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text('More Info'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
