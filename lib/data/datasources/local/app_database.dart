import 'package:memoria/core/constants/app_constants.dart';
import 'package:memoria/core/constants/db_constants.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Owns the single SQLite connection and schema for the whole app. Six
/// tables per the spec: documents, embeddings, metadata, recent_searches,
/// index_status, settings — see DATABASE_SCHEMA.md for the full ER diagram.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    final opened = await _open();
    _database = opened;
    return opened;
  }

  Future<Database> _open() async {
    final directory = await getApplicationDocumentsDirectory();
    final dbPath = p.join(directory.path, AppConstants.databaseName);

    return openDatabase(
      dbPath,
      version: AppConstants.databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbConstants.tableDocuments} (
        ${DbConstants.colId} TEXT PRIMARY KEY,
        ${DbConstants.colTitle} TEXT NOT NULL,
        ${DbConstants.colPath} TEXT NOT NULL UNIQUE,
        ${DbConstants.colType} TEXT NOT NULL,
        ${DbConstants.colCreatedDate} INTEGER NOT NULL,
        ${DbConstants.colModifiedDate} INTEGER NOT NULL,
        ${DbConstants.colOcrText} TEXT NOT NULL,
        ${DbConstants.colHash} TEXT NOT NULL,
        ${DbConstants.colSizeBytes} INTEGER NOT NULL,
        ${DbConstants.colIndexedAt} INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_documents_type ON ${DbConstants.tableDocuments}(${DbConstants.colType})',
    );
    await db.execute(
      'CREATE INDEX idx_documents_indexed_at ON ${DbConstants.tableDocuments}(${DbConstants.colIndexedAt})',
    );

    await db.execute('''
      CREATE TABLE ${DbConstants.tableEmbeddings} (
        ${DbConstants.colEmbeddingId} TEXT PRIMARY KEY,
        ${DbConstants.colDocumentId} TEXT NOT NULL
          REFERENCES ${DbConstants.tableDocuments}(${DbConstants.colId}) ON DELETE CASCADE,
        ${DbConstants.colVector} BLOB NOT NULL,
        ${DbConstants.colDimension} INTEGER NOT NULL,
        ${DbConstants.colChunkIndex} INTEGER NOT NULL,
        ${DbConstants.colChunkText} TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_embeddings_document_id ON ${DbConstants.tableEmbeddings}(${DbConstants.colDocumentId})',
    );

    await db.execute('''
      CREATE TABLE ${DbConstants.tableMetadata} (
        ${DbConstants.colMetaId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.colMetaDocumentId} TEXT NOT NULL
          REFERENCES ${DbConstants.tableDocuments}(${DbConstants.colId}) ON DELETE CASCADE,
        ${DbConstants.colMetaKey} TEXT NOT NULL,
        ${DbConstants.colMetaValue} TEXT NOT NULL,
        UNIQUE(${DbConstants.colMetaDocumentId}, ${DbConstants.colMetaKey})
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableRecentSearches} (
        ${DbConstants.colSearchId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.colQuery} TEXT NOT NULL,
        ${DbConstants.colSearchedAt} INTEGER NOT NULL,
        ${DbConstants.colResultCount} INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableIndexStatus} (
        ${DbConstants.colStatusPath} TEXT PRIMARY KEY,
        ${DbConstants.colStatusHash} TEXT NOT NULL,
        ${DbConstants.colStatusLastChecked} INTEGER NOT NULL,
        ${DbConstants.colStatusState} TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableSettings} (
        ${DbConstants.colSettingKey} TEXT PRIMARY KEY,
        ${DbConstants.colSettingValue} TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
