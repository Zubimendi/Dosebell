import 'package:dosebell/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Dosebell app shell renders Today', (WidgetTester tester) async {
    await tester.pumpWidget(const DosebellApp());

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Demo medication'), findsOneWidget);
  });
}
