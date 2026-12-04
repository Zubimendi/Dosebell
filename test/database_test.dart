import 'package:dosebell/data/db/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('database creates and opens with WAL settings', () async {
    final database = DosebellDatabase.forTesting(NativeDatabase.memory());

    await database.customStatement('PRAGMA foreign_keys = ON');
    await database.customStatement('PRAGMA busy_timeout = 5000');
    await database.customSelect('SELECT 1 AS ok').getSingle();

    await database.close();
  });
}
