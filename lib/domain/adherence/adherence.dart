import '../dose/dose.dart';

final class AdherenceSummary {
  const AdherenceSummary({
    required this.taken,
    required this.skipped,
    required this.missed,
  });

  final int taken;
  final int skipped;
  final int missed;

  double get percent {
    final denominator = taken + skipped + missed;
    return denominator == 0 ? 0 : taken / denominator;
  }
}

AdherenceSummary adherenceForWindow({
  required List<Dose> doses,
  required DateTime start,
  required DateTime end,
}) {
  var taken = 0;
  var skipped = 0;
  var missed = 0;

  for (final dose in doses) {
    if (dose.scheduledAt.isBefore(start) || dose.scheduledAt.isAfter(end)) {
      continue;
    }
    switch (dose.status) {
      case DoseStatus.taken:
        taken++;
      case DoseStatus.skipped:
        skipped++;
      case DoseStatus.missed:
        missed++;
      case DoseStatus.pending:
      case DoseStatus.snoozed:
        break;
    }
  }

  return AdherenceSummary(taken: taken, skipped: skipped, missed: missed);
}
