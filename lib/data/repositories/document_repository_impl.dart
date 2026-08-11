import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:memoria/core/error/exceptions.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/utils/hash_util.dart';
import 'package:memoria/core/utils/result.dart';
import 'package:memoria/data/datasources/local/document_local_datasource.dart';
import 'package:memoria/data/datasources/local/embedding_local_datasource.dart';
import 'package:memoria/data/datasources/local/index_status_local_datasource.dart';
import 'package:memoria/data/datasources/local/settings_local_datasource.dart';
import 'package:memoria/data/models/document_model.dart';
import 'package:memoria/data/models/embedding_model.dart';
import 'package:memoria/data/services/indexing_service.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/index_status_entity.dart';
import 'package:memoria/domain/repositories/document_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const List<String> _supportedExtensions = [
  '.pdf',
  '.jpg',
  '.jpeg',
  '.png',
  '.webp',
  '.bmp',
];

const String _watchedFoldersKey = 'watched_folders';

class DocumentRepositoryImpl implements DocumentRepository {
  DocumentRepositoryImpl({
    required DocumentLocalDataSource documentDataSource,
    required EmbeddingLocalDataSource embeddingDataSource,
    required IndexStatusLocalDataSource indexStatusDataSource,
    required SettingsLocalDataSource settingsDataSource,
    required IndexingService indexingService,
  })  : _documentDataSource = documentDataSource,
        _embeddingDataSource = embeddingDataSource,
        _indexStatusDataSource = indexStatusDataSource,
        _settingsDataSource = settingsDataSource,
        _indexingService = indexingService;

  final DocumentLocalDataSource _documentDataSource;
  final EmbeddingLocalDataSource _embeddingDataSource;
  final IndexStatusLocalDataSource _indexStatusDataSource;
  final SettingsLocalDataSource _settingsDataSource;
  final IndexingService _indexingService;

  final StreamController<IndexStatusEntity> _statusController = StreamController.broadcast();
  IndexStatusEntity _status = const IndexStatusEntity.idle();

  void _emit(IndexStatusEntity status) {
    _status = status;
    _statusController.add(status);
  }

  @override
  Stream<IndexStatusEntity> watchIndexStatus() {
    return Stream.multi((controller) {
      controller.add(_status);
      final sub = _statusController.stream.listen(controller.add);
      controller.onCancel = sub.cancel;
    });
  }

  DocumentType _inferType(String path) {
    final ext = p.extension(path).toLowerCase();
    if (ext == '.pdf') return DocumentType.pdf;
    final normalizedPath = path.toLowerCase();
    if (normalizedPath.contains('screenshot')) return DocumentType.screenshot;
    return DocumentType.image;
  }

  Future<DocumentEntity> _indexAndPersist(String path, DocumentType type, {String? titleOverride}) async {
    final existing = await _documentDataSource.getByPath(path);
    final id = existing?.id ?? HashUtil.sha256OfString(path);

    final result = await _indexingService.indexFile(
      id: id,
      path: path,
      type: type,
      existingTitle: titleOverride ?? existing?.title,
      existingCreatedDate: existing?.createdDate,
    );

    await _documentDataSource.upsert(DocumentModel.fromEntity(result.document));
    await _embeddingDataSource.replaceForDocument(
      id,
      result.embeddings.map(EmbeddingModel.fromEntity).toList(),
    );
    await _indexStatusDataSource.upsert(path: path, hash: result.document.hash, state: 'indexed');

    return result.document;
  }

  @override
  Future<Result<DocumentEntity>> importFile(String filePath, DocumentType type) async {
    _emit(IndexStatusEntity(
      phase: IndexingPhase.extracting,
      processed: 0,
      total: 1,
      currentFileName: p.basename(filePath),
    ));
    try {
      final document = await _indexAndPersist(filePath, type);
      _emit(const IndexStatusEntity.idle());
      return Result.ok(document);
    } on MemoriaException catch (e) {
      _emit(IndexStatusEntity(
        phase: IndexingPhase.error,
        processed: 0,
        total: 1,
        errorMessage: e.message,
      ));
      return Result.err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<List<DocumentEntity>>> importFolder(String folderPath) async {
    final directory = Directory(folderPath);
    if (!await directory.exists()) {
      return const Result.err(FileMissingFailure('That folder no longer exists.'));
    }

    final filesToImport = <String>[];
    try {
      await for (final entity in directory.list(recursive: true, followLinks: false)) {
        if (entity is File && _supportedExtensions.contains(p.extension(entity.path).toLowerCase())) {
          filesToImport.add(entity.path);
        }
      }
    } on FileSystemException {
      return const Result.err(PermissionFailure('Permission denied while scanning that folder.'));
    }

    final imported = <DocumentEntity>[];
    for (var i = 0; i < filesToImport.length; i++) {
      final path = filesToImport[i];
      _emit(IndexStatusEntity(
        phase: IndexingPhase.embedding,
        processed: i,
        total: filesToImport.length,
        currentFileName: p.basename(path),
      ));
      try {
        imported.add(await _indexAndPersist(path, _inferType(path)));
      } on MemoriaException {
        // Skip this file but keep processing the rest of the folder.
        continue;
      }
    }

    await _rememberWatchedFolder(folderPath);
    _emit(const IndexStatusEntity.idle());
    return Result.ok(imported);
  }

  Future<void> _rememberWatchedFolder(String folderPath) async {
    final all = await _settingsDataSource.getAll();
    final raw = all[_watchedFoldersKey];
    final folders = <String>{
      if (raw != null) ...List<String>.from(jsonDecode(raw) as List),
      folderPath,
    };
    await _settingsDataSource.setValue(_watchedFoldersKey, jsonEncode(folders.toList()));
  }

  Future<Directory> _notesDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final notesDir = Directory(p.join(docsDir.path, 'notes'));
    if (!await notesDir.exists()) {
      await notesDir.create(recursive: true);
    }
    return notesDir;
  }

  @override
  Future<Result<DocumentEntity>> createNote({required String title, required String content}) async {
    try {
      final notesDir = await _notesDirectory();
      final fileName = 'note_${DateTime.now().microsecondsSinceEpoch}.txt';
      final file = File(p.join(notesDir.path, fileName));
      await file.writeAsString(content);

      final id = HashUtil.sha256OfString(file.path);
      final indexed = await _indexingService.indexFile(
        id: id,
        path: file.path,
        type: DocumentType.note,
        existingTitle: title,
      );
      await _documentDataSource.upsert(DocumentModel.fromEntity(indexed.document));
      await _embeddingDataSource.replaceForDocument(
        id,
        indexed.embeddings.map(EmbeddingModel.fromEntity).toList(),
      );
      await _indexStatusDataSource.upsert(path: file.path, hash: indexed.document.hash, state: 'indexed');
      return Result.ok(indexed.document);
    } on MemoriaException catch (e) {
      return Result.err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<DocumentEntity>> updateNote({
    required String id,
    required String title,
    required String content,
  }) async {
    try {
      final existing = await _documentDataSource.getById(id);
      if (existing == null) {
        return const Result.err(FileMissingFailure('This note no longer exists.'));
      }
      await File(existing.path).writeAsString(content);
      final document = await _indexAndPersist(existing.path, DocumentType.note, titleOverride: title);
      return Result.ok(document);
    } on MemoriaException catch (e) {
      return Result.err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> deleteDocument(String id) async {
    try {
      final existing = await _documentDataSource.getById(id);
      await _documentDataSource.delete(id);
      if (existing != null) {
        await _indexStatusDataSource.deleteByPath(existing.path);
        if (existing.type == DocumentType.note) {
          final file = File(existing.path);
          if (await file.exists()) {
            await file.delete();
          }
        }
      }
      return const Result.ok(null);
    } catch (e) {
      return const Result.err(DatabaseFailure('Failed to delete document.'));
    }
  }

  @override
  Future<Result<DocumentEntity?>> getDocumentById(String id) async {
    try {
      final model = await _documentDataSource.getById(id);
      return Result.ok(model?.toEntity());
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<List<DocumentEntity>>> getRecentlyIndexed({int limit = 10}) async {
    try {
      final models = await _documentDataSource.getRecentlyIndexed(limit: limit);
      return Result.ok(models.map((m) => m.toEntity()).toList());
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<List<DocumentEntity>>> getAllDocuments({DocumentType? filterType}) async {
    try {
      final models = await _documentDataSource.getAll(filterType: filterType);
      return Result.ok(models.map((m) => m.toEntity()).toList());
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<Map<DocumentType, int>>> getCountsByType() async {
    try {
      return Result.ok(await _documentDataSource.getCountsByType());
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<void>> reindexAll() async {
    try {
      final all = await _documentDataSource.getAll();
      for (var i = 0; i < all.length; i++) {
        final doc = all[i];
        _emit(IndexStatusEntity(
          phase: IndexingPhase.embedding,
          processed: i,
          total: all.length,
          currentFileName: doc.title,
        ));
        try {
          await _indexAndPersist(doc.path, doc.type);
        } on MemoriaException {
          continue;
        }
      }
      _emit(const IndexStatusEntity.idle());
      return const Result.ok(null);
    } catch (e) {
      _emit(IndexStatusEntity(phase: IndexingPhase.error, processed: 0, total: 0, errorMessage: '$e'));
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<void>> runIncrementalIndex() async {
    try {
      _emit(const IndexStatusEntity(phase: IndexingPhase.scanning, processed: 0, total: 0));

      // 1. Re-check every previously indexed document: gone → remove,
      //    changed mtime → re-index, unchanged → skip (the whole point of
      //    incremental indexing).
      final existingDocs = await _documentDataSource.getAll();
      for (final doc in existingDocs) {
        final file = File(doc.path);
        if (!await file.exists()) {
          await _documentDataSource.delete(doc.id);
          await _indexStatusDataSource.deleteByPath(doc.path);
          continue;
        }
        final stat = await file.stat();
        if (stat.modified.isAfter(doc.modifiedDate)) {
          try {
            await _indexAndPersist(doc.path, doc.type);
          } on MemoriaException {
            continue;
          }
        }
      }

      // 2. Rescan every folder the user has ever imported from, to pick up
      //    files that were added since the last run.
      final settings = await _settingsDataSource.getAll();
      final rawFolders = settings[_watchedFoldersKey];
      final folders = rawFolders != null ? List<String>.from(jsonDecode(rawFolders) as List) : <String>[];
      final knownPaths = (await _documentDataSource.getAllPaths()).toSet();

      for (final folderPath in folders) {
        final directory = Directory(folderPath);
        if (!await directory.exists()) continue;
        try {
          await for (final entity in directory.list(recursive: true, followLinks: false)) {
            if (entity is! File) continue;
            if (!_supportedExtensions.contains(p.extension(entity.path).toLowerCase())) continue;
            if (knownPaths.contains(entity.path)) continue;
            try {
              await _indexAndPersist(entity.path, _inferType(entity.path));
            } on MemoriaException {
              continue;
            }
          }
        } on FileSystemException {
          continue;
        }
      }

      _emit(const IndexStatusEntity.idle());
      return const Result.ok(null);
    } catch (e) {
      _emit(IndexStatusEntity(phase: IndexingPhase.error, processed: 0, total: 0, errorMessage: '$e'));
      return const Result.err(DatabaseFailure());
    }
  }
}
