import 'package:dosebell/core/result.dart';
import 'package:dosebell/domain/plan/plan_types.dart';
import 'package:dosebell/platform/notifications/fake_gateway.dart';
import 'package:dosebell/platform/notifications/reconciler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PlannedAlert alert(String doseId, DateTime fireAt) => PlannedAlert(
    notificationId: doseId.hashCode & 0x7fffffff,
    doseId: doseId,
    fireAt: fireAt,
    kind: PlannedAlertKind.main,
    repeatIndex: 0,
    contentMode: NotificationContentMode.generic,
  );

  test('reconciler adds missing alerts and keeps matching alerts', () async {
    final gateway = FakeNotificationGateway();
    final reconciler = NotificationReconciler(gateway);
    final fireAt = DateTime.utc(2026, 12, 4, 14);

    final first = await reconciler.reconcile(<PlannedAlert>[
      alert('dose1', fireAt),
    ], exactAllowed: true);
    final second = await reconciler.reconcile(<PlannedAlert>[
      alert('dose1', fireAt),
    ], exactAllowed: true);

    expect(first, isA<Ok<ReconcileSummary, dynamic>>());
    expect(second, isA<Ok<ReconcileSummary, dynamic>>());
    expect(gateway.pending, hasLength(1));
  });

  test('reconciler cancels an extra and adds a changed alert', () async {
    final gateway = FakeNotificationGateway();
    final reconciler = NotificationReconciler(gateway);

    await reconciler.reconcile(<PlannedAlert>[
      alert('dose1', DateTime.utc(2026, 12, 4, 14)),
    ], exactAllowed: true);
    final changed = await reconciler.reconcile(<PlannedAlert>[
      alert('dose1', DateTime.utc(2026, 12, 4, 15)),
    ], exactAllowed: true);

    expect(changed, isA<Ok<ReconcileSummary, dynamic>>());
  });
}
