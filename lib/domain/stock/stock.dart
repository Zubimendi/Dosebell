int applyStockDelta({
  required int stockHundredths,
  required int deltaHundredths,
}) {
  final next = stockHundredths + deltaHundredths;
  return next < 0 ? 0 : next;
}

int stockAfterTaken({
  required int stockHundredths,
  required int doseAmountHundredths,
}) {
  return applyStockDelta(
    stockHundredths: stockHundredths,
    deltaHundredths: -doseAmountHundredths,
  );
}

int restoreStockAfterUndo({
  required int stockHundredths,
  required int doseAmountHundredths,
}) {
  return applyStockDelta(
    stockHundredths: stockHundredths,
    deltaHundredths: doseAmountHundredths,
  );
}

int forecastDays({
  required int stockHundredths,
  required int averageDailyUseHundredths,
}) {
  if (averageDailyUseHundredths <= 0) {
    return 0;
  }
  return stockHundredths ~/ averageDailyUseHundredths;
}
