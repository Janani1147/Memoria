import 'package:memoria/core/constants/db_constants.dart';
import 'package:memoria/data/datasources/local/app_database.dart';
import 'package:memoria/data/models/embedding_model.dart';
import 'package:sqflite/sqflite.dart';

class EmbeddingLocalDataSource {
  EmbeddingLocalDataSource(this._db);

  final AppDatabase _db;

  Future<void> replaceForDocument(String documentId, List<EmbeddingModel> embeddings) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.delete(
        DbConstants.tableEmbeddings,
        where: '${DbConstants.colDocumentId} = ?',
        whereArgs: [documentId],
      );
      final batch = txn.batch();
      for (final embedding in embeddings) {
        batch.insert(DbConstants.tableEmbeddings, embedding.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> deleteForDocument(String documentId) async {
    final db = await _db.database;
    await db.delete(
      DbConstants.tableEmbeddings,
      where: '${DbConstants.colDocumentId} = ?',
      whereArgs: [documentId],
    );
  }

  /// Every stored chunk embedding, joined against its document type for
  /// filtering. The personal-document corpus this app targets (hundreds to
  /// low thousands of files) comfortably fits an in-memory brute-force scan
  /// without needing an approximate-nearest-neighbor index.
  Future<List<EmbeddingModel>> getAll() async {
    final db = await _db.database;
    final rows = await db.query(DbConstants.tableEmbeddings);
    return rows.map(EmbeddingModel.fromMap).toList();
  }

  Future<List<EmbeddingModel>> getForDocument(String documentId) async {
    final db = await _db.database;
    final rows = await db.query(
      DbConstants.tableEmbeddings,
      where: '${DbConstants.colDocumentId} = ?',
      whereArgs: [documentId],
      orderBy: DbConstants.colChunkIndex,
    );
    return rows.map(EmbeddingModel.fromMap).toList();
  }
}
