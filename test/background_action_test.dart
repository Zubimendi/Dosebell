import 'package:dosebell/core/result.dart';
import 'package:dosebell/data/db/database.dart';
import 'package:dosebell/domain/dose/state_machine.dart';
import 'package:dosebell/platform/background/action_use_case.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('background action is idempotent across repeated take calls', () async {
    final database = DosebellDatabase.forTesting(NativeDatabase.memory());
    final now = DateTime.utc(2026, 12, 4, 12);

    await database
        .into(database.doses)
        .insert(
          DosesCompanion.insert(
            id: 'dose00000000001',
            medicationId: 'med000000000001',
            scheduledAt: now
                .subtract(const Duration(hours: 1))
                .millisecondsSinceEpoch,
            scheduledLocal: '2026-12-04T11:00',
            timezone: 'Africa/Lagos',
            amount: 100,
            scheduleVersion: 1,
            createdAt: now.millisecondsSinceEpoch,
            updatedAt: now.millisecondsSinceEpoch,
          ),
        );

    const useCase = BackgroundActionUseCase();
    final first = await useCase.applyAction(
      database: database,
      doseId: 'dose00000000001',
      transition: DoseTransition.take,
      now: now,
    );
    final second = await useCase.applyAction(
      database: database,
      doseId: 'dose00000000001',
      transition: DoseTransition.take,
      now: now,
    );

    expect(first, isA<Ok<bool, dynamic>>());
    expect(second, isA<Ok<bool, dynamic>>());
    final row = await (database.select(
      database.doses,
    )..where((table) => table.id.equals('dose00000000001'))).getSingle();
    expect(row.status, 'taken');

    await database.close();
  });
}
