import 'package:flutter/material.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Semantics(
            label: 'Dosebell is ready',
            child: Text('Dosebell', style: theme.textTheme.titleLarge),
          ),
        ),
      ),
    );
  }
}
