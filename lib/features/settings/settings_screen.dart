import 'package:flutter/material.dart';

import '../../app/theme/dosebell_tokens.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(DosebellSpacing.x4),
        children: const <Widget>[
          ListTile(
            leading: Icon(Icons.health_and_safety_outlined),
            title: Text('Reminder health'),
            subtitle: Text('Checks notification and alarm reliability'),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('Reminder preferences'),
            subtitle: Text('Missed window, snooze, repeats, and privacy'),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            leading: Icon(Icons.dark_mode_outlined),
            title: Text('Theme'),
            subtitle: Text('System'),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('About Dosebell'),
            subtitle: Text('This app gives no medical advice'),
          ),
        ],
      ),
    );
  }
}
