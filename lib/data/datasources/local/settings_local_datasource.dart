import 'package:memoria/core/constants/db_constants.dart';
import 'package:memoria/data/datasources/local/app_database.dart';
import 'package:sqflite/sqflite.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._db);

  final AppDatabase _db;

  Future<Map<String, String>> getAll() async {
    final db = await _db.database;
    final rows = await db.query(DbConstants.tableSettings);
    return {
      for (final row in rows) row[DbConstants.colSettingKey] as String: row[DbConstants.colSettingValue] as String,
    };
  }

  Future<void> setValue(String key, String value) async {
    final db = await _db.database;
    await db.insert(
      DbConstants.tableSettings,
      {DbConstants.colSettingKey: key, DbConstants.colSettingValue: value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> setValues(Map<String, String> values) async {
    final db = await _db.database;
    final batch = db.batch();
    for (final entry in values.entries) {
      batch.insert(
        DbConstants.tableSettings,
        {DbConstants.colSettingKey: entry.key, DbConstants.colSettingValue: entry.value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
}
