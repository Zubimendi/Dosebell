import '../../core/errors.dart';
import '../../core/result.dart';
import '../../domain/plan/plan_types.dart';
import 'gateway.dart';

final class ReconcileSummary {
  const ReconcileSummary({
    required this.added,
    required this.cancelled,
    required this.kept,
  });

  final int added;
  final int cancelled;
  final int kept;
}

final class NotificationReconciler {
  const NotificationReconciler(this.gateway);

  final NotificationGateway gateway;

  Future<Result<ReconcileSummary, AppError>> reconcile(
    List<PlannedAlert> plan, {
    required bool exactAllowed,
  }) async {
    try {
      final pending = await gateway.pendingNotifications();
      final planById = <int, PlannedAlert>{
        for (final alert in plan) alert.notificationId: alert,
      };
      var added = 0;
      var cancelled = 0;
      var kept = 0;

      for (final notification in pending) {
        final wanted = planById[notification.id];
        if (wanted == null ||
            wanted.fireAt != notification.fireAt ||
            wanted.contentMode.name != notification.contentVersion) {
          if (!await gateway.cancel(notification.id)) {
            return const Err<ReconcileSummary, AppError>(
              AppError(
                AppErrorKind.platform,
                subtype: AppErrorSubtype.schedulerFailed,
              ),
            );
          }
          cancelled++;
        } else {
          kept++;
        }
      }

      for (final alert in plan) {
        final existing = pending.where(
          (item) => item.id == alert.notificationId,
        );
        if (existing.isNotEmpty) {
          final notification = existing.single;
          if (notification.fireAt == alert.fireAt &&
              notification.contentVersion == alert.contentMode.name) {
            continue;
          }
        }
        if (!await gateway.schedule(alert, exactAllowed: exactAllowed)) {
          return const Err<ReconcileSummary, AppError>(
            AppError(
              AppErrorKind.platform,
              subtype: AppErrorSubtype.schedulerFailed,
            ),
          );
        }
        added++;
      }

      return Ok<ReconcileSummary, AppError>(
        ReconcileSummary(added: added, cancelled: cancelled, kept: kept),
      );
    } catch (_) {
      return const Err<ReconcileSummary, AppError>(
        AppError(
          AppErrorKind.platform,
          subtype: AppErrorSubtype.schedulerFailed,
        ),
      );
    }
  }
}
