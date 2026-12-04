import 'package:drift/drift.dart';

class Doses extends Table {
  TextColumn get id => text()();
  TextColumn get medicationId => text()();
  IntColumn get scheduledAt => integer()();
  TextColumn get scheduledLocal => text()();
  TextColumn get timezone => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get snoozedUntil => integer().nullable()();
  IntColumn get takenAt => integer().nullable()();
  IntColumn get amount => integer()();
  TextColumn get source => text().withDefault(const Constant('scheduled'))();
  TextColumn get note => text().nullable()();
  IntColumn get scheduleVersion => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
