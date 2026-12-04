import 'package:flutter_local_notifications/flutter_local_notifications.dart';

enum DoseNotificationAction { taken, snooze10, snooze30, snooze60, skipped }

final class NotificationActionPayload {
  const NotificationActionPayload({required this.doseId, required this.action});

  final String doseId;
  final DoseNotificationAction action;
}

NotificationActionPayload? parseNotificationAction(
  NotificationResponse response,
) {
  final payload = response.payload;
  if (payload == null) {
    return null;
  }
  final parts = payload.split('|');
  if (parts.length != 2) {
    return null;
  }
  final action = switch (parts[1]) {
    'taken' => DoseNotificationAction.taken,
    'snooze10' => DoseNotificationAction.snooze10,
    'snooze30' => DoseNotificationAction.snooze30,
    'snooze60' => DoseNotificationAction.snooze60,
    'skipped' => DoseNotificationAction.skipped,
    _ => null,
  };
  return action == null
      ? null
      : NotificationActionPayload(doseId: parts[0], action: action);
}

@pragma('vm:entry-point')
void onNotificationAction(NotificationResponse response) {
  parseNotificationAction(response);
}
