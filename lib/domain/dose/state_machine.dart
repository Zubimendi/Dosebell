import '../../core/errors.dart';
import '../../core/result.dart';
import 'dose.dart';

enum DoseTransition { take, skip, snooze, miss, undo }

final class DoseStateMachine {
  const DoseStateMachine();

  Result<Dose, AppError> transition({
    required Dose dose,
    required DoseTransition transition,
    required DateTime now,
    DateTime? takenAt,
    DateTime? snoozedUntil,
  }) {
    switch (transition) {
      case DoseTransition.take:
        if (dose.status == DoseStatus.taken) {
          return Ok<Dose, AppError>(dose);
        }
        if (dose.status != DoseStatus.pending &&
            dose.status != DoseStatus.snoozed &&
            dose.status != DoseStatus.missed) {
          return const Err<Dose, AppError>(AppError(AppErrorKind.validation));
        }
        final recordedTime = takenAt ?? now;
        if (recordedTime.isAfter(now)) {
          return const Err<Dose, AppError>(AppError(AppErrorKind.validation));
        }
        return Ok<Dose, AppError>(
          dose.copyWith(
            status: DoseStatus.taken,
            takenAt: recordedTime,
            snoozedUntil: null,
          ),
        );

      case DoseTransition.skip:
        if (dose.status == DoseStatus.skipped) {
          return Ok<Dose, AppError>(dose);
        }
        if (dose.status != DoseStatus.pending &&
            dose.status != DoseStatus.snoozed) {
          return const Err<Dose, AppError>(AppError(AppErrorKind.validation));
        }
        return Ok<Dose, AppError>(
          dose.copyWith(status: DoseStatus.skipped, snoozedUntil: null),
        );

      case DoseTransition.snooze:
        if (dose.status != DoseStatus.pending &&
            dose.status != DoseStatus.snoozed) {
          return const Err<Dose, AppError>(AppError(AppErrorKind.validation));
        }
        if (snoozedUntil == null || !snoozedUntil.isAfter(now)) {
          return const Err<Dose, AppError>(AppError(AppErrorKind.validation));
        }
        if (dose.status == DoseStatus.snoozed &&
            dose.snoozedUntil == snoozedUntil) {
          return Ok<Dose, AppError>(dose);
        }
        return Ok<Dose, AppError>(
          dose.copyWith(status: DoseStatus.snoozed, snoozedUntil: snoozedUntil),
        );

      case DoseTransition.miss:
        if (dose.status == DoseStatus.missed) {
          return Ok<Dose, AppError>(dose);
        }
        if (dose.status != DoseStatus.pending &&
            dose.status != DoseStatus.snoozed) {
          return const Err<Dose, AppError>(AppError(AppErrorKind.validation));
        }
        return Ok<Dose, AppError>(dose.copyWith(status: DoseStatus.missed));

      case DoseTransition.undo:
        if (dose.status == DoseStatus.pending) {
          return Ok<Dose, AppError>(dose);
        }
        if (dose.status != DoseStatus.taken &&
            dose.status != DoseStatus.skipped &&
            dose.status != DoseStatus.missed) {
          return const Err<Dose, AppError>(AppError(AppErrorKind.validation));
        }
        return Ok<Dose, AppError>(
          dose.copyWith(
            status: DoseStatus.pending,
            snoozedUntil: null,
            takenAt: null,
          ),
        );
    }
  }
}
