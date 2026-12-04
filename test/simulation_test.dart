import 'dart:math';

import 'package:dosebell/domain/dose/dose.dart';
import 'package:dosebell/domain/plan/plan_types.dart';
import 'package:dosebell/domain/plan/planner.dart';
import 'package:dosebell/platform/notifications/fake_gateway.dart';
import 'package:dosebell/platform/notifications/reconciler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('200 seeded 30-day simulation runs preserve alert invariants', () async {
    for (var seed = 1; seed <= 200; seed++) {
      final random = Random(seed);
      var now = DateTime.utc(2026, 12, 4, 8);
      final gateway = FakeNotificationGateway();
      final reconcile = NotificationReconciler(gateway);

      for (var step = 0; step < 30 * 4; step++) {
        now = now.add(Duration(minutes: random.nextInt(241)));
        final doses = List<Dose>.generate(random.nextInt(20) + 1, (index) {
          final status = index % 7 == 0
              ? DoseStatus.taken
              : index % 11 == 0
              ? DoseStatus.skipped
              : DoseStatus.pending;
          return Dose(
            id: 'seed${seed}dose${index.toString().padLeft(8, '0')}',
            medicationId: 'med$index',
            scheduledAt: now.add(Duration(minutes: index * 15)),
            status: status,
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

        expect(plan.length, lessThanOrEqualTo(60));
        expect(
          plan.map((alert) => alert.notificationId).toSet(),
          hasLength(plan.length),
        );
        expect(
          plan.where((alert) => alert.kind == PlannedAlertKind.main).length,
          lessThanOrEqualTo(60),
        );

        await reconcile.reconcile(plan, exactAllowed: random.nextBool());
        await reconcile.reconcile(plan, exactAllowed: random.nextBool());
      }
    }
  });
}
