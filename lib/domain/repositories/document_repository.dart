import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/index_status_entity.dart';

abstract interface class DocumentRepository {
  /// Imports and fully indexes (OCR/extract → clean → embed → store) a
  /// single file. [type] disambiguates image vs. screenshot for files where
  /// the caller already knows the intent (e.g. picked via a "screenshots"
  /// filter); pass [DocumentType.image] otherwise.
  Future<Result<DocumentEntity>> importFile(String filePath, DocumentType type);

  /// Recursively imports every supported file under [folderPath]. Partial
  /// failures (one corrupt file among many) don't abort the batch — see
  /// [ImportFolderUseCase] for how per-file failures are surfaced.
  Future<Result<List<DocumentEntity>>> importFolder(String folderPath);

  Future<Result<DocumentEntity>> createNote({required String title, required String content});

  Future<Result<DocumentEntity>> updateNote({
    required String id,
    required String title,
    required String content,
  });

  Future<Result<void>> deleteDocument(String id);

  Future<Result<DocumentEntity?>> getDocumentById(String id);

  Future<Result<List<DocumentEntity>>> getRecentlyIndexed({int limit = 10});

  Future<Result<List<DocumentEntity>>> getAllDocuments({DocumentType? filterType});

  Future<Result<Map<DocumentType, int>>> getCountsByType();

  /// Re-processes every stored document (used after a settings change like
  /// switching embedding model, or a manual "Rebuild index" action).
  Future<Result<void>> reindexAll();

  /// Scans all previously-imported source paths, hashes them, and
  /// (re)indexes anything new/changed while removing entries for files that
  /// no longer exist. This is what the WorkManager background task calls.
  Future<Result<void>> runIncrementalIndex();

  /// Live progress for whatever indexing operation is currently running.
  Stream<IndexStatusEntity> watchIndexStatus();
}
