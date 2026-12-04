import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../../core/result.dart';
import '../db/database.dart';

final class DoseRepository {
  DoseRepository(this.database);

  final DosebellDatabase database;

  Future<Result<List<Dose>, AppError>> unresolved() async {
    try {
      final rows =
          await (database.select(database.doses)..where(
                (table) =>
                    table.status.equals('pending') |
                    table.status.equals('snoozed'),
              ))
              .get();
      return Ok<List<Dose>, AppError>(rows);
    } catch (_) {
      return const Err<List<Dose>, AppError>(AppError(AppErrorKind.local));
    }
  }

  Future<Result<bool, AppError>> upsert(DosesCompanion dose) async {
    try {
      await database.into(database.doses).insertOnConflictUpdate(dose);
      return const Ok<bool, AppError>(true);
    } catch (_) {
      return const Err<bool, AppError>(AppError(AppErrorKind.local));
    }
  }

  Future<Result<bool, AppError>> setStatus({
    required String doseId,
    required String status,
    required int nowMillis,
    int? snoozedUntil,
    int? takenAt,
  }) async {
    try {
      await (database.update(
        database.doses,
      )..where((table) => table.id.equals(doseId))).write(
        DosesCompanion(
          status: Value<String>(status),
          snoozedUntil: Value<int?>(snoozedUntil),
          takenAt: Value<int?>(takenAt),
          updatedAt: Value<int>(nowMillis),
        ),
      );
      return const Ok<bool, AppError>(true);
    } catch (_) {
      return const Err<bool, AppError>(AppError(AppErrorKind.local));
    }
  }
}
