import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/weather_alert_model.dart';
import '../providers/alerts_provider.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 1, vsync: this);
    // Load alerts on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AlertsProvider>().loadAlerts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.primary),
        title: Text(
          'Weather Alerts',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          indicatorColor: Theme.of(context).colorScheme.primary,
          tabs: const [
            Tab(text: 'Active Alerts'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildActiveAlertsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateAlertDialog,
        tooltip: 'Create New Alert',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildActiveAlertsTab() {
    return Consumer<AlertsProvider>(
      builder: (context, alertsProvider, _) {
        final activeAlerts = alertsProvider.activeAlerts;

        if (activeAlerts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_off_outlined,
                    size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text('No active alerts',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Colors.grey[600])),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: activeAlerts.length,
          itemBuilder: (context, index) {
            return _buildAlertCard(activeAlerts[index], isActive: true);
          },
        );
      },
    );
  }

  Widget _buildAlertCard(WeatherAlertModel alert, {required bool isActive}) {
    final Color severityColor = _getSeverityColor(alert.severity);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(color: severityColor, width: 4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getAlertTypeLabel(alert.alertType),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          alert.location,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: severityColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      alert.severity.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: severityColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Threshold: ${alert.threshold}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.grey[700]),
              ),
              if (alert.triggeredAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Triggered: ${_formatDateTime(alert.triggeredAt!)}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isActive)
                    Tooltip(
                      message: 'Edit alert',
                      child: IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () => _showEditAlertDialog(alert),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  Tooltip(
                    message: 'Delete alert',
                    child: IconButton(
                      icon: const Icon(Icons.delete, size: 20),
                      color: Colors.red[400],
                      onPressed: () => _confirmDeleteAlert(alert.id),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  if (isActive)
                    Tooltip(
                      message: 'Archive alert',
                      child: IconButton(
                        icon: const Icon(Icons.archive, size: 20),
                        onPressed: () => context
                            .read<AlertsProvider>()
                            .toggleAlertStatus(alert.id),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateAlertDialog() {
    _showAlertDialog(null);
  }

  void _showEditAlertDialog(WeatherAlertModel alert) {
    _showAlertDialog(alert);
  }

  void _showAlertDialog(WeatherAlertModel? alert) {
    String alertType = alert?.alertType ?? 'storm';
    String location = alert?.location ?? '';
    String severity = alert?.severity ?? 'moderate';
    String threshold = alert?.threshold ?? '';
    bool notificationsEnabled = alert?.notificationsEnabled ?? true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(alert == null ? 'Create Alert' : 'Edit Alert'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Alert Type Dropdown
                    Text('Alert Type',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    DropdownButton<String>(
                      value: alertType,
                      isExpanded: true,
                      items: ['storm', 'rain', 'snow', 'cold', 'heat', 'wind']
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(_getAlertTypeLabel(type)),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          alertType = value ?? 'storm';
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Location Input
                    Text('Location',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    TextField(
                      controller: TextEditingController(text: location),
                      decoration: InputDecoration(
                        hintText: 'Enter city name or "Current Location"',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                      onChanged: (value) {
                        location = value;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Severity Dropdown
                    Text('Severity',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    DropdownButton<String>(
                      value: severity,
                      isExpanded: true,
                      items: ['low', 'moderate', 'high']
                          .map((sev) => DropdownMenuItem(
                                value: sev,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: _getSeverityColor(sev),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(sev.toUpperCase()),
                                  ],
                                ),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          severity = value ?? 'moderate';
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Threshold Input
                    Text('Threshold',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    TextField(
                      controller: TextEditingController(text: threshold),
                      decoration: InputDecoration(
                        hintText: 'e.g., temp > 35°C, wind > 25 km/h',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                      maxLines: 2,
                      onChanged: (value) {
                        threshold = value;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Notifications Toggle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Enable Notifications',
                            style: Theme.of(context).textTheme.labelLarge),
                        Switch(
                          value: notificationsEnabled,
                          onChanged: (value) {
                            setState(() {
                              notificationsEnabled = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (location.isEmpty || threshold.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please fill in all fields')),
                      );
                      return;
                    }

                    if (alert == null) {
                      // Create new alert
                      await context.read<AlertsProvider>().createAlert(
                            alertType: alertType,
                            location: location,
                            severity: severity,
                            threshold: threshold,
                            notificationsEnabled: notificationsEnabled,
                          );
                    } else {
                      // Update existing alert
                      final updated = alert.copyWith(
                        alertType: alertType,
                        location: location,
                        severity: severity,
                        threshold: threshold,
                        notificationsEnabled: notificationsEnabled,
                      );
                      await context.read<AlertsProvider>().updateAlert(updated);
                    }

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(alert == null
                                ? 'Alert created'
                                : 'Alert updated')),
                      );
                    }
                  },
                  child: Text(alert == null ? 'Create' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteAlert(String alertId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Alert'),
        content: const Text('Are you sure you want to delete this alert?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AlertsProvider>().deleteAlert(alertId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Alert deleted')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[400]),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return const Color(0xFFFF6B6B);
      case 'moderate':
        return const Color(0xFFFFD93D);
      case 'low':
        return const Color(0xFF6BCB77);
      default:
        return Colors.grey;
    }
  }

  String _getAlertTypeLabel(String alertType) {
    const labels = {
      'storm': '⛈️ Storm Alert',
      'rain': '🌧️ Rain Alert',
      'snow': '❄️ Snow Alert',
      'cold': '🥶 Cold Alert',
      'heat': '🔥 Heat Alert',
      'wind': '💨 Wind Alert',
    };
    return labels[alertType] ?? alertType;
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
