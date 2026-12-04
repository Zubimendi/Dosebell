import 'package:dosebell/app/theme/dosebell_theme.dart';
import 'package:dosebell/app/theme/dosebell_tokens.dart';
import 'package:dosebell/app/widgets/dosebell_button.dart';
import 'package:dosebell/app/widgets/dosebell_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('base button meets Taken target height', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: DosebellTheme.light(),
        home: const Scaffold(
          body: DosebellPrimaryButton(
            label: 'Taken',
            onPressed: null,
            minHeight: DosebellSizing.takenButtonHeight,
          ),
        ),
      ),
    );

    final button = tester.getSize(find.byType(FilledButton));
    expect(button.height, DosebellSizing.takenButtonHeight);
  });

  testWidgets('light and dark themes render status content', (
    WidgetTester tester,
  ) async {
    for (final theme in <ThemeData>[
      DosebellTheme.light(),
      DosebellTheme.dark(),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: DosebellStatusChip(
              label: 'Taken',
              icon: Icons.check_circle,
              color: Color(0xFF1F7A3D),
            ),
          ),
        ),
      );

      expect(find.text('Taken'), findsOneWidget);
    }
  });
}
