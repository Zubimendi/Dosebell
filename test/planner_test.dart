import 'package:dosebell/domain/dose/dose.dart';
import 'package:dosebell/domain/plan/plan_types.dart';
import 'package:dosebell/domain/plan/planner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 4, 12);

  test('planner prioritizes main alerts and the 60 cap', () {
    final doses = List<Dose>.generate(80, (index) {
      return Dose(
        id: 'dose${index.toString().padLeft(12, '0')}',
        medicationId: 'med000000000001',
        scheduledAt: now.add(Duration(minutes: index * 5)),
        status: DoseStatus.pending,
        amountHundredths: 100,
      );
    });

    final plan = planAlerts(
      unresolvedDoses: doses,
      preferences: const PlannerPreferences(
        repeatEnabled: false,
        repeatCount: 0,
        repeatInterval: Duration(minutes: 10),
        contentMode: NotificationContentMode.generic,
      ),
      now: now,
    );

    expect(plan, hasLength(60));
    expect(plan.every((alert) => alert.kind == PlannedAlertKind.main), isTrue);
  });

  test('repeat alerts stay within 12 hours and the cap', () {
    final dose = Dose(
      id: 'dose00000000001',
      medicationId: 'med000000000001',
      scheduledAt: now.add(const Duration(minutes: 5)),
      status: DoseStatus.snoozed,
      amountHundredths: 100,
      snoozedUntil: now.add(const Duration(minutes: 5)),
    );

    final plan = planAlerts(
      unresolvedDoses: <Dose>[dose],
      preferences: const PlannerPreferences(
        repeatEnabled: true,
        repeatCount: 3,
        repeatInterval: Duration(minutes: 10),
        contentMode: NotificationContentMode.medicationName,
      ),
      now: now,
      cap: 60,
    );

    expect(plan, hasLength(4));
    expect(plan.first.kind, PlannedAlertKind.main);
  });

  test('resolved doses create no alerts', () {
    final dose = Dose(
      id: 'dose00000000001',
      medicationId: 'med000000000001',
      scheduledAt: now,
      status: DoseStatus.taken,
      amountHundredths: 100,
    );

    final plan = planAlerts(
      unresolvedDoses: <Dose>[dose],
      preferences: const PlannerPreferences(
        repeatEnabled: true,
        repeatCount: 3,
        repeatInterval: Duration(minutes: 10),
        contentMode: NotificationContentMode.generic,
      ),
      now: now,
    );

    expect(plan, isEmpty);
  });
}
