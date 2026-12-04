import 'package:drift/drift.dart';

class Medications extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get strengthText => text().nullable()();
  TextColumn get form => text().withDefault(const Constant('tablet'))();
  IntColumn get color => integer()();
  TextColumn get icon => text().withDefault(const Constant('pill'))();
  TextColumn get instructions => text().nullable()();
  TextColumn get schedule => text()();
  IntColumn get scheduleVersion => integer().withDefault(const Constant(1))();
  IntColumn get doseAmount => integer().withDefault(const Constant(100))();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  IntColumn get stockAmount => integer().nullable()();
  IntColumn get refillDays => integer().withDefault(const Constant(5))();
  IntColumn get minGapMinutes => integer().nullable()();
  IntColumn get repeatOverride => integer().nullable()();
  IntColumn get archivedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
