import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../../core/result.dart';
import '../db/database.dart';

final class MedicationRepository {
  MedicationRepository(this.database);

  final DosebellDatabase database;

  Future<Result<List<Medication>, AppError>> active() async {
    try {
      final rows =
          await (database.select(database.medications)..where(
                (table) => table.deletedAt.isNull() & table.archivedAt.isNull(),
              ))
              .get();
      return Ok<List<Medication>, AppError>(rows);
    } catch (_) {
      return const Err<List<Medication>, AppError>(
        AppError(AppErrorKind.local),
      );
    }
  }

  Future<Result<bool, AppError>> upsert(MedicationsCompanion medication) async {
    try {
      await database
          .into(database.medications)
          .insertOnConflictUpdate(medication);
      return const Ok<bool, AppError>(true);
    } catch (_) {
      return const Err<bool, AppError>(AppError(AppErrorKind.local));
    }
  }
}
