import 'package:flutter/material.dart';

import '../../app/theme/dosebell_tokens.dart';
import '../../app/widgets/dosebell_empty_state.dart';

class MedicationsScreen extends StatelessWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Medications')),
      floatingActionButton: Semantics(
        button: true,
        label: 'Add medication',
        child: FloatingActionButton(
          onPressed: () => _openEditor(context),
          tooltip: 'Add medication',
          child: const Icon(Icons.add),
        ),
      ),
      body: const SafeArea(
        child: Center(
          child: DosebellEmptyState(
            title: 'No medications',
            message: 'Add a medication to preview and schedule its doses.',
            actionLabel: null,
          ),
        ),
      ),
    );
  }

  void _openEditor(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _MedicationEditor(),
    );
  }
}

class _MedicationEditor extends StatefulWidget {
  const _MedicationEditor();

  @override
  State<_MedicationEditor> createState() => _MedicationEditorState();
}

class _MedicationEditorState extends State<_MedicationEditor> {
  final _name = TextEditingController();
  final _times = <String>['08:00', '20:00'];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(DosebellSpacing.x4),
        child: ListView(
          shrinkWrap: true,
          children: <Widget>[
            Text(
              'Add medication',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: DosebellSpacing.x4),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Medication name'),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: DosebellSpacing.x4),
            Text('Daily times', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: DosebellSpacing.x2),
            Wrap(
              spacing: DosebellSpacing.x2,
              children: _times
                  .map((time) => Chip(label: Text(time)))
                  .toList(growable: false),
            ),
            const SizedBox(height: DosebellSpacing.x4),
            Text(
              'Next doses: daily at 8:00 AM and 8:00 PM',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: DosebellSpacing.x6),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Save medication'),
            ),
          ],
        ),
      ),
    );
  }
}
