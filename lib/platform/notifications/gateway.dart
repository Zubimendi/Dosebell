import '../../domain/plan/plan_types.dart';

final class PendingNotification {
  const PendingNotification({
    required this.id,
    required this.doseId,
    required this.fireAt,
    required this.contentVersion,
  });

  final int id;
  final String doseId;
  final DateTime fireAt;
  final String contentVersion;
}

abstract interface class NotificationGateway {
  Future<List<PendingNotification>> pendingNotifications();
  Future<bool> schedule(PlannedAlert alert, {required bool exactAllowed});
  Future<bool> cancel(int notificationId);
  Future<bool> cancelDose(String doseId);
}
