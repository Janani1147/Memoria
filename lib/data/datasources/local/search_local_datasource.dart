import 'package:memoria/core/constants/app_constants.dart';
import 'package:memoria/core/constants/db_constants.dart';
import 'package:memoria/data/datasources/local/app_database.dart';
import 'package:memoria/data/models/recent_search_model.dart';

class SearchLocalDataSource {
  SearchLocalDataSource(this._db);

  final AppDatabase _db;

  Future<void> insertSearch(String query, int resultCount) async {
    final db = await _db.database;
    await db.insert(DbConstants.tableRecentSearches, {
      DbConstants.colQuery: query,
      DbConstants.colSearchedAt: DateTime.now().millisecondsSinceEpoch,
      DbConstants.colResultCount: resultCount,
    });

    // Keep the table bounded: drop anything past the most recent N.
    await db.rawDelete('''
      DELETE FROM ${DbConstants.tableRecentSearches}
      WHERE ${DbConstants.colSearchId} NOT IN (
        SELECT ${DbConstants.colSearchId} FROM ${DbConstants.tableRecentSearches}
        ORDER BY ${DbConstants.colSearchedAt} DESC
        LIMIT ${AppConstants.maxRecentSearches}
      )
    ''');
  }

  Future<List<RecentSearchModel>> getRecent({int limit = 20}) async {
    final db = await _db.database;
    final rows = await db.query(
      DbConstants.tableRecentSearches,
      orderBy: '${DbConstants.colSearchedAt} DESC',
      limit: limit,
    );
    return rows.map(RecentSearchModel.fromMap).toList();
  }

  Future<void> deleteById(int id) async {
    final db = await _db.database;
    await db.delete(DbConstants.tableRecentSearches, where: '${DbConstants.colSearchId} = ?', whereArgs: [id]);
  }

  Future<void> clear() async {
    final db = await _db.database;
    await db.delete(DbConstants.tableRecentSearches);
  }

  Future<List<String>> suggestFromHistory(String prefix, {int limit = 6}) async {
    final db = await _db.database;
    final rows = await db.query(
      DbConstants.tableRecentSearches,
      columns: [DbConstants.colQuery],
      where: '${DbConstants.colQuery} LIKE ?',
      whereArgs: ['$prefix%'],
      groupBy: DbConstants.colQuery,
      orderBy: '${DbConstants.colSearchedAt} DESC',
      limit: limit,
    );
    return rows.map((r) => r[DbConstants.colQuery] as String).toList();
  }
}
