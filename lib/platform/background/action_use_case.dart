import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../../core/result.dart';
import '../../data/db/database.dart';
import '../../domain/dose/dose.dart' as domain;
import '../../domain/dose/state_machine.dart';

final class BackgroundActionUseCase {
  const BackgroundActionUseCase();

  Future<Result<bool, AppError>> applyAction({
    required DosebellDatabase database,
    required String doseId,
    required DoseTransition transition,
    required DateTime now,
    DateTime? snoozedUntil,
  }) async {
    try {
      final row = await (database.select(
        database.doses,
      )..where((table) => table.id.equals(doseId))).getSingleOrNull();
      if (row == null) {
        return const Err<bool, AppError>(AppError(AppErrorKind.notFound));
      }

      final status = domain.DoseStatus.values.byName(row.status);
      final dose = domain.Dose(
        id: row.id,
        medicationId: row.medicationId,
        scheduledAt: DateTime.fromMillisecondsSinceEpoch(
          row.scheduledAt,
          isUtc: true,
        ),
        status: status,
        amountHundredths: row.amount,
        snoozedUntil: row.snoozedUntil == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                row.snoozedUntil!,
                isUtc: true,
              ),
        takenAt: row.takenAt == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(row.takenAt!, isUtc: true),
      );

      const machine = DoseStateMachine();
      final result = machine.transition(
        dose: dose,
        transition: transition,
        now: now,
        snoozedUntil: snoozedUntil,
      );

      return await result.when(
        ok: (updated) async {
          await (database.update(
            database.doses,
          )..where((table) => table.id.equals(doseId))).write(
            DosesCompanion(
              status: Value<String>(updated.status.name),
              snoozedUntil: Value<int?>(
                updated.snoozedUntil?.millisecondsSinceEpoch,
              ),
              takenAt: Value<int?>(updated.takenAt?.millisecondsSinceEpoch),
              updatedAt: Value<int>(now.millisecondsSinceEpoch),
            ),
          );
          return const Ok<bool, AppError>(true);
        },
        err: (error) async => Err<bool, AppError>(error),
      );
    } catch (_) {
      return const Err<bool, AppError>(AppError(AppErrorKind.local));
    }
  }
}
