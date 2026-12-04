import 'package:flutter/material.dart';

import '../../app/theme/dosebell_tokens.dart';
import '../../app/widgets/dosebell_button.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  bool _taken = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(DosebellSpacing.x4),
          children: <Widget>[
            Text('Today', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: DosebellSpacing.x4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(DosebellSpacing.x4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Demo medication',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: DosebellSpacing.x2),
                    Text(
                      'Scheduled at 8:00 AM',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: DosebellSpacing.x4),
                    if (_taken)
                      const Chip(label: Text('Taken'))
                    else
                      DosebellPrimaryButton(
                        label: 'Taken',
                        minHeight: DosebellSizing.takenButtonHeight,
                        onPressed: () {
                          setState(() => _taken = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Marked Taken'),
                              action: SnackBarAction(
                                label: 'Undo',
                                onPressed: () => setState(() => _taken = false),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
