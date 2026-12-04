import 'package:flutter/material.dart';

import '../../app/theme/dosebell_tokens.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: ListView(
        padding: const EdgeInsets.all(DosebellSpacing.x4),
        children: <Widget>[
          Text('Adherence', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: DosebellSpacing.x2),
          const Text('Taken / (Taken + Skipped + Missed)'),
          const SizedBox(height: DosebellSpacing.x4),
          const Card(child: ListTile(title: Text('No recorded outcomes yet'))),
        ],
      ),
    );
  }
}
