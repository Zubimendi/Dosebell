import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../../core/ids.dart';
import '../../core/result.dart';
import '../../data/db/database.dart';
import '../schedule/expand.dart';
import '../schedule/schedule.dart';

final class DoseMaterializer {
  const DoseMaterializer();

  DoseSchedule parseSchedule(String json) {
    final value = jsonDecode(json);
    if (value is! Map<String, Object?>) {
      throw const FormatException('Invalid schedule');
    }
    switch (value['type']) {
      case 'daily':
        return DailySchedule(
          List<String>.from(value['times'] as List<Object?>),
        );
      case 'weekdays':
        return WeekdaysSchedule(
          Set<int>.from(value['days'] as List<Object?>),
          List<String>.from(value['times'] as List<Object?>),
        );
      case 'everyNDays':
        return EveryNDaysSchedule(
          value['n'] as int,
          value['anchor'] as String,
          List<String>.from(value['times'] as List<Object?>),
        );
      default:
        return const AsNeededSchedule();
    }
  }

  Future<Result<int, AppError>> regenerate({
    required DosebellDatabase database,
    required Medication medication,
    required DateTime now,
    required String timezoneName,
  }) async {
    try {
      var inserted = 0;
      final planned = expandSchedule(
        schedule: parseSchedule(medication.schedule),
        fromUtc: now,
        toUtc: now.add(const Duration(days: 14)),
        startDate: medication.startDate,
        endDate: medication.endDate,
        timezoneName: timezoneName,
      );

      await database.transaction(() async {
        for (final plannedDose in planned) {
          final doseId = DosebellIds.doseId(
            medication.id,
            plannedDose.scheduledAtUtc.millisecondsSinceEpoch,
          );
          final existing = await (database.select(
            database.doses,
          )..where((table) => table.id.equals(doseId))).getSingleOrNull();
          if (existing != null) {
            continue;
          }
          await database
              .into(database.doses)
              .insert(
                DosesCompanion.insert(
                  id: doseId,
                  medicationId: medication.id,
                  scheduledAt:
                      plannedDose.scheduledAtUtc.millisecondsSinceEpoch,
                  scheduledLocal: plannedDose.localDateTime,
                  timezone: timezoneName,
                  amount: medication.doseAmount,
                  scheduleVersion: medication.scheduleVersion,
                  createdAt: now.millisecondsSinceEpoch,
                  updatedAt: now.millisecondsSinceEpoch,
                ),
              );
          inserted++;
        }

        final obsolete =
            await (database.select(database.doses)..where(
                  (table) =>
                      table.medicationId.equals(medication.id) &
                      table.status.equals('pending'),
                ))
                .get();
        final scheduledIds = planned.map((dose) {
          return DosebellIds.doseId(
            medication.id,
            dose.scheduledAtUtc.millisecondsSinceEpoch,
          );
        }).toSet();
        for (final dose in obsolete) {
          if (!scheduledIds.contains(dose.id)) {
            await (database.delete(
              database.doses,
            )..where((table) => table.id.equals(dose.id))).go();
          }
        }
      });
      return Ok<int, AppError>(inserted);
    } catch (_) {
      return const Err<int, AppError>(AppError(AppErrorKind.local));
    }
  }
}
