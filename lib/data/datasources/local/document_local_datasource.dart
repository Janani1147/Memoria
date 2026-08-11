import 'package:memoria/core/constants/db_constants.dart';
import 'package:memoria/data/datasources/local/app_database.dart';
import 'package:memoria/data/models/document_model.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:sqflite/sqflite.dart';

class DocumentLocalDataSource {
  DocumentLocalDataSource(this._db);

  final AppDatabase _db;

  Future<void> upsert(DocumentModel document) async {
    final db = await _db.database;
    await db.insert(
      DbConstants.tableDocuments,
      document.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete(DbConstants.tableDocuments, where: '${DbConstants.colId} = ?', whereArgs: [id]);
  }

  Future<void> deleteByPath(String path) async {
    final db = await _db.database;
    await db.delete(DbConstants.tableDocuments, where: '${DbConstants.colPath} = ?', whereArgs: [path]);
  }

  Future<DocumentModel?> getById(String id) async {
    final db = await _db.database;
    final rows = await db.query(
      DbConstants.tableDocuments,
      where: '${DbConstants.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DocumentModel.fromMap(rows.first);
  }

  Future<DocumentModel?> getByPath(String path) async {
    final db = await _db.database;
    final rows = await db.query(
      DbConstants.tableDocuments,
      where: '${DbConstants.colPath} = ?',
      whereArgs: [path],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DocumentModel.fromMap(rows.first);
  }

  Future<List<DocumentModel>> getAll({DocumentType? filterType}) async {
    final db = await _db.database;
    final rows = await db.query(
      DbConstants.tableDocuments,
      where: filterType != null ? '${DbConstants.colType} = ?' : null,
      whereArgs: filterType != null ? [filterType.storageValue] : null,
      orderBy: '${DbConstants.colModifiedDate} DESC',
    );
    return rows.map(DocumentModel.fromMap).toList();
  }

  Future<List<DocumentModel>> getRecentlyIndexed({int limit = 10}) async {
    final db = await _db.database;
    final rows = await db.query(
      DbConstants.tableDocuments,
      orderBy: '${DbConstants.colIndexedAt} DESC',
      limit: limit,
    );
    return rows.map(DocumentModel.fromMap).toList();
  }

  Future<Map<DocumentType, int>> getCountsByType() async {
    final db = await _db.database;
    final rows = await db.rawQuery(
      'SELECT ${DbConstants.colType} as type, COUNT(*) as count FROM ${DbConstants.tableDocuments} '
      'GROUP BY ${DbConstants.colType}',
    );
    final result = <DocumentType, int>{};
    for (final row in rows) {
      final type = DocumentType.fromStorageValue(row['type'] as String);
      result[type] = row['count'] as int;
    }
    return result;
  }

  Future<int> getTotalCount() async {
    final db = await _db.database;
    final rows = await db.rawQuery('SELECT COUNT(*) as count FROM ${DbConstants.tableDocuments}');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<int> getTotalSizeBytes() async {
    final db = await _db.database;
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(${DbConstants.colSizeBytes}), 0) as total FROM ${DbConstants.tableDocuments}',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<DateTime?> getLastIndexedAt() async {
    final db = await _db.database;
    final rows = await db.rawQuery(
      'SELECT MAX(${DbConstants.colIndexedAt}) as latest FROM ${DbConstants.tableDocuments}',
    );
    final latest = Sqflite.firstIntValue(rows);
    if (latest == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(latest);
  }

  Future<List<String>> getAllPaths() async {
    final db = await _db.database;
    final rows = await db.query(DbConstants.tableDocuments, columns: [DbConstants.colPath]);
    return rows.map((r) => r[DbConstants.colPath] as String).toList();
  }
}
