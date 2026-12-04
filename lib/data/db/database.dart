import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/doses.dart';
import 'tables/medications.dart';
import 'tables/support.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: <Type>[
    Medications,
    Doses,
    StockEvents,
    Settings,
    NotificationMaps,
    Outbox,
    SyncStates,
  ],
)
class DosebellDatabase extends _$DosebellDatabase {
  DosebellDatabase() : super(driftDatabase(name: 'dosebell'));

  DosebellDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (migrator) async {
        await migrator.createAll();
        await customStatement('PRAGMA foreign_keys = ON');
        await customStatement('PRAGMA busy_timeout = 5000');
        await customStatement('PRAGMA journal_mode = WAL');
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
        await customStatement('PRAGMA busy_timeout = 5000');
      },
    );
  }
}
