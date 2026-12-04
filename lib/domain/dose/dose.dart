enum DoseStatus { pending, snoozed, taken, skipped, missed }

final class Dose {
  const Dose({
    required this.id,
    required this.medicationId,
    required this.scheduledAt,
    required this.status,
    required this.amountHundredths,
    this.snoozedUntil,
    this.takenAt,
  });

  final String id;
  final String medicationId;
  final DateTime scheduledAt;
  final DoseStatus status;
  final int amountHundredths;
  final DateTime? snoozedUntil;
  final DateTime? takenAt;

  Dose copyWith({
    DoseStatus? status,
    DateTime? snoozedUntil,
    DateTime? takenAt,
  }) {
    return Dose(
      id: id,
      medicationId: medicationId,
      scheduledAt: scheduledAt,
      status: status ?? this.status,
      amountHundredths: amountHundredths,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      takenAt: takenAt ?? this.takenAt,
    );
  }
}
