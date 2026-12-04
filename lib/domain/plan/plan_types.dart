enum PlannedAlertKind { main, repeat }

enum NotificationContentMode { generic, medicationName }

final class PlannedAlert {
  const PlannedAlert({
    required this.notificationId,
    required this.doseId,
    required this.fireAt,
    required this.kind,
    required this.repeatIndex,
    required this.contentMode,
  });

  final int notificationId;
  final String doseId;
  final DateTime fireAt;
  final PlannedAlertKind kind;
  final int repeatIndex;
  final NotificationContentMode contentMode;
}
