import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _dailyReminders = true;
  bool _weeklyReports = true;
  bool _achievementAlerts = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _dailyReminders = prefs.getBool('daily_reminders') ?? true;
      _weeklyReports = prefs.getBool('weekly_reports') ?? true;
      _achievementAlerts = prefs.getBool('achievement_alerts') ?? false;
    });
  }

  void _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildToggleCard(
            '🌱 Daily Reminders',
            'Get reminded to log your emissions',
            _dailyReminders,
            (value) {
              setState(() => _dailyReminders = value);
              _saveSetting('daily_reminders', value);
            },
          ),
          _buildToggleCard(
            '📊 Weekly Reports',
            'Receive your carbon footprint summary',
            _weeklyReports,
            (value) {
              setState(() => _weeklyReports = value);
              _saveSetting('weekly_reports', value);
            },
          ),
          _buildToggleCard(
            '🏆 Achievement Alerts',
            'Celebrate your eco-friendly milestones',
            _achievementAlerts,
            (value) {
              setState(() => _achievementAlerts = value);
              _saveSetting('achievement_alerts', value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToggleCard(
      String title, String subtitle, bool value, Function(bool) onChanged) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
        value: value,
        onChanged: onChanged,
        activeColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
