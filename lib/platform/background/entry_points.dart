import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../notifications/actions.dart';

@pragma('vm:entry-point')
void dosebellBackgroundNotificationResponse(NotificationResponse response) {
  onNotificationAction(response);
}
