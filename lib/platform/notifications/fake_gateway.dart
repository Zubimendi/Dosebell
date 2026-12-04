import '../../domain/plan/plan_types.dart';
import 'gateway.dart';

final class FakeNotificationGateway implements NotificationGateway {
  FakeNotificationGateway();

  final Map<int, PendingNotification> pending = <int, PendingNotification>{};

  @override
  Future<List<PendingNotification>> pendingNotifications() async {
    return pending.values.toList(growable: false);
  }

  @override
  Future<bool> schedule(
    PlannedAlert alert, {
    required bool exactAllowed,
  }) async {
    pending[alert.notificationId] = PendingNotification(
      id: alert.notificationId,
      doseId: alert.doseId,
      fireAt: alert.fireAt,
      contentVersion: alert.contentMode.name,
    );
    return true;
  }

  @override
  Future<bool> cancel(int notificationId) async {
    pending.remove(notificationId);
    return true;
  }

  @override
  Future<bool> cancelDose(String doseId) async {
    pending.removeWhere((_, notification) => notification.doseId == doseId);
    return true;
  }
}
