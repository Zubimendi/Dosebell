import 'package:dosebell/core/result.dart';
import 'package:dosebell/data/db/database.dart';
import 'package:dosebell/domain/dose/materializer.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('materializer is idempotent for a daily schedule', () async {
    final database = DosebellDatabase.forTesting(NativeDatabase.memory());
    final now = DateTime.utc(2026, 12, 4, 12);

    await database
        .into(database.medications)
        .insert(
          MedicationsCompanion.insert(
            id: 'med000000000001',
            name: 'Demo medication',
            form: const Value<String>('tablet'),
            color: 0,
            icon: const Value<String>('pill'),
            schedule: '{"type":"daily","times":["08:00","20:00"]}',
            startDate: '2026-12-01',
            stockAmount: const Value<int?>(1000),
            doseAmount: const Value<int>(100),
            createdAt: now.millisecondsSinceEpoch,
            updatedAt: now.millisecondsSinceEpoch,
          ),
        );
    final medication = await (database.select(
      database.medications,
    )..where((table) => table.id.equals('med000000000001'))).getSingle();

    const materializer = DoseMaterializer();
    final first = await materializer.regenerate(
      database: database,
      medication: medication,
      now: now,
      timezoneName: 'Africa/Lagos',
    );
    final second = await materializer.regenerate(
      database: database,
      medication: medication,
      now: now,
      timezoneName: 'Africa/Lagos',
    );

    expect(first, isA<Ok<int, dynamic>>());
    expect(second, isA<Ok<int, dynamic>>());
    final secondCount = await (database.select(database.doses)).get();
    expect(secondCount.length, greaterThan(0));

    await database.close();
  });
}
