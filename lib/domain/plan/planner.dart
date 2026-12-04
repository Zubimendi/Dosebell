import '../../core/ids.dart';
import '../dose/dose.dart';
import 'plan_types.dart';

final class PlannerPreferences {
  const PlannerPreferences({
    required this.repeatEnabled,
    required this.repeatCount,
    required this.repeatInterval,
    required this.contentMode,
  });

  final bool repeatEnabled;
  final int repeatCount;
  final Duration repeatInterval;
  final NotificationContentMode contentMode;
}

List<PlannedAlert> planAlerts({
  required List<Dose> unresolvedDoses,
  required PlannerPreferences preferences,
  required DateTime now,
  int cap = 60,
}) {
  final mains = <PlannedAlert>[];
  for (final dose in unresolvedDoses) {
    if (dose.status != DoseStatus.pending &&
        dose.status != DoseStatus.snoozed) {
      continue;
    }

    final fireAt = dose.status == DoseStatus.snoozed
        ? (dose.snoozedUntil ?? dose.scheduledAt)
        : dose.scheduledAt;
    if (fireAt.isBefore(now.subtract(const Duration(seconds: 60)))) {
      continue;
    }

    mains.add(
      PlannedAlert(
        notificationId: DosebellIds.notificationId(dose.id, 'main'),
        doseId: dose.id,
        fireAt: fireAt,
        kind: PlannedAlertKind.main,
        repeatIndex: 0,
        contentMode: preferences.contentMode,
      ),
    );
  }

  mains.sort((a, b) => a.fireAt.compareTo(b.fireAt));
  final plan = mains.take(cap).toList(growable: true);

  if (!preferences.repeatEnabled) {
    return plan;
  }

  final repeatWindowEnd = now.add(const Duration(hours: 12));
  for (final main in mains) {
    if (plan.length >= cap) {
      break;
    }
    if (main.fireAt.isAfter(repeatWindowEnd)) {
      break;
    }

    for (var index = 1; index <= preferences.repeatCount; index++) {
      if (plan.length >= cap) {
        break;
      }
      final repeatAt = main.fireAt.add(preferences.repeatInterval * index);
      plan.add(
        PlannedAlert(
          notificationId: DosebellIds.notificationId(
            main.doseId,
            'repeat:$index',
          ),
          doseId: main.doseId,
          fireAt: repeatAt,
          kind: PlannedAlertKind.repeat,
          repeatIndex: index,
          contentMode: preferences.contentMode,
        ),
      );
    }
  }

  plan.sort((a, b) {
    final fireOrder = a.fireAt.compareTo(b.fireAt);
    return fireOrder != 0 ? fireOrder : a.doseId.compareTo(b.doseId);
  });
  return plan;
}
