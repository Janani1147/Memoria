import 'package:memoria/core/constants/db_constants.dart';
import 'package:memoria/data/datasources/local/app_database.dart';
import 'package:sqflite/sqflite.dart';

/// Tracks the last-seen SHA-256 hash of every source path Memoria has ever
/// indexed, independent of the `documents` table, so incremental indexing
/// can cheaply detect "new", "modified" (hash changed) and "deleted"
/// (present here, missing on disk) files without re-reading content.
class IndexStatusLocalDataSource {
  IndexStatusLocalDataSource(this._db);

  final AppDatabase _db;

  Future<void> upsert({required String path, required String hash, required String state}) async {
    final db = await _db.database;
    await db.insert(
      DbConstants.tableIndexStatus,
      {
        DbConstants.colStatusPath: path,
        DbConstants.colStatusHash: hash,
        DbConstants.colStatusLastChecked: DateTime.now().millisecondsSinceEpoch,
        DbConstants.colStatusState: state,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getHash(String path) async {
    final db = await _db.database;
    final rows = await db.query(
      DbConstants.tableIndexStatus,
      columns: [DbConstants.colStatusHash],
      where: '${DbConstants.colStatusPath} = ?',
      whereArgs: [path],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first[DbConstants.colStatusHash] as String;
  }

  Future<List<String>> getAllPaths() async {
    final db = await _db.database;
    final rows = await db.query(DbConstants.tableIndexStatus, columns: [DbConstants.colStatusPath]);
    return rows.map((r) => r[DbConstants.colStatusPath] as String).toList();
  }

  Future<void> deleteByPath(String path) async {
    final db = await _db.database;
    await db.delete(DbConstants.tableIndexStatus, where: '${DbConstants.colStatusPath} = ?', whereArgs: [path]);
  }
}
