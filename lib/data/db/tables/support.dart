import 'package:drift/drift.dart';

class StockEvents extends Table {
  TextColumn get id => text()();
  TextColumn get medicationId => text()();
  TextColumn get kind => text()();
  IntColumn get delta => integer()();
  IntColumn get at => integer()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}

class NotificationMaps extends Table {
  IntColumn get notificationId => integer()();
  TextColumn get doseId => text()();
  TextColumn get kind => text()();
  IntColumn get fireAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{notificationId};
}

class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get op => text()();
  TextColumn get payload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get nextAttemptAt => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get lastError => text().nullable()();
  IntColumn get createdAt => integer()();
}

class SyncStates extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}
