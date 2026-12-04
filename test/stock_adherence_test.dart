import 'package:dosebell/domain/adherence/adherence.dart';
import 'package:dosebell/domain/dose/dose.dart';
import 'package:dosebell/domain/stock/stock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stock taken floors at zero and undo restores amount', () {
    expect(stockAfterTaken(stockHundredths: 50, doseAmountHundredths: 100), 0);
    expect(
      restoreStockAfterUndo(stockHundredths: 0, doseAmountHundredths: 100),
      100,
    );
  });

  test('forecast uses whole days and returns zero for unknown usage', () {
    expect(
      forecastDays(stockHundredths: 1250, averageDailyUseHundredths: 300),
      4,
    );
    expect(
      forecastDays(stockHundredths: 1250, averageDailyUseHundredths: 0),
      0,
    );
  });

  test('adherence excludes pending and snoozed doses', () {
    final start = DateTime.utc(2026, 12, 1);
    final end = DateTime.utc(2026, 12, 7);
    Dose dose(int day, DoseStatus status) => Dose(
      id: 'dose$day',
      medicationId: 'med1',
      scheduledAt: DateTime.utc(2026, 12, day),
      status: status,
      amountHundredths: 100,
    );

    final summary = adherenceForWindow(
      doses: <Dose>[
        dose(1, DoseStatus.taken),
        dose(2, DoseStatus.skipped),
        dose(3, DoseStatus.missed),
        dose(4, DoseStatus.pending),
        dose(5, DoseStatus.snoozed),
      ],
      start: start,
      end: end,
    );

    expect(summary.taken, 1);
    expect(summary.skipped, 1);
    expect(summary.missed, 1);
    expect(summary.percent, closeTo(1 / 3, 0.001));
  });
}
