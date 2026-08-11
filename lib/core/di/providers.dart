import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/data/datasources/local/app_database.dart';
import 'package:memoria/data/datasources/local/document_local_datasource.dart';
import 'package:memoria/data/datasources/local/embedding_local_datasource.dart';
import 'package:memoria/data/datasources/local/index_status_local_datasource.dart';
import 'package:memoria/data/datasources/local/search_local_datasource.dart';
import 'package:memoria/data/datasources/local/settings_local_datasource.dart';
import 'package:memoria/data/repositories/document_repository_impl.dart';
import 'package:memoria/data/repositories/search_repository_impl.dart';
import 'package:memoria/data/repositories/settings_repository_impl.dart';
import 'package:memoria/data/repositories/statistics_repository_impl.dart';
import 'package:memoria/data/services/embedding_service.dart';
import 'package:memoria/data/services/indexing_service.dart';
import 'package:memoria/data/services/ocr_service.dart';
import 'package:memoria/data/services/pdf_service.dart';
import 'package:memoria/data/services/thumbnail_service.dart';
import 'package:memoria/domain/repositories/document_repository.dart';
import 'package:memoria/domain/repositories/search_repository.dart';
import 'package:memoria/domain/repositories/settings_repository.dart';
import 'package:memoria/domain/repositories/statistics_repository.dart';
import 'package:memoria/domain/usecases/create_note_usecase.dart';
import 'package:memoria/domain/usecases/document_management_usecases.dart';
import 'package:memoria/domain/usecases/get_statistics_usecase.dart';
import 'package:memoria/domain/usecases/import_document_usecase.dart';
import 'package:memoria/domain/usecases/import_folder_usecase.dart';
import 'package:memoria/domain/usecases/recent_searches_usecase.dart';
import 'package:memoria/domain/usecases/search_documents_usecase.dart';
import 'package:memoria/domain/usecases/settings_usecases.dart';

/// Dependency-injection graph, wired by hand with Riverpod `Provider`s
/// (Clean Architecture layering enforced by import direction: data →
/// domain ← presentation, never the reverse) instead of a separate
/// service-locator package.

// --- Infrastructure ---------------------------------------------------------

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final documentLocalDataSourceProvider = Provider<DocumentLocalDataSource>((ref) {
  return DocumentLocalDataSource(ref.watch(appDatabaseProvider));
});

final embeddingLocalDataSourceProvider = Provider<EmbeddingLocalDataSource>((ref) {
  return EmbeddingLocalDataSource(ref.watch(appDatabaseProvider));
});

final searchLocalDataSourceProvider = Provider<SearchLocalDataSource>((ref) {
  return SearchLocalDataSource(ref.watch(appDatabaseProvider));
});

final settingsLocalDataSourceProvider = Provider<SettingsLocalDataSource>((ref) {
  return SettingsLocalDataSource(ref.watch(appDatabaseProvider));
});

final indexStatusLocalDataSourceProvider = Provider<IndexStatusLocalDataSource>((ref) {
  return IndexStatusLocalDataSource(ref.watch(appDatabaseProvider));
});

// --- Services --------------------------------------------------------------

final ocrServiceProvider = Provider<OcrService>((ref) {
  final service = OcrService();
  ref.onDispose(service.dispose);
  return service;
});

final pdfServiceProvider = Provider<PdfService>((ref) {
  return PdfService(ref.watch(ocrServiceProvider));
});

final embeddingServiceProvider = Provider<EmbeddingService>((ref) {
  final service = EmbeddingService();
  ref.onDispose(service.dispose);
  return service;
});

final thumbnailServiceProvider = Provider<ThumbnailService>((ref) => ThumbnailService());

final indexingServiceProvider = Provider<IndexingService>((ref) {
  return IndexingService(
    ocrService: ref.watch(ocrServiceProvider),
    pdfService: ref.watch(pdfServiceProvider),
    embeddingService: ref.watch(embeddingServiceProvider),
  );
});

// --- Repositories ------------------------------------------------------------

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepositoryImpl(
    documentDataSource: ref.watch(documentLocalDataSourceProvider),
    embeddingDataSource: ref.watch(embeddingLocalDataSourceProvider),
    indexStatusDataSource: ref.watch(indexStatusLocalDataSourceProvider),
    settingsDataSource: ref.watch(settingsLocalDataSourceProvider),
    indexingService: ref.watch(indexingServiceProvider),
  );
});

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepositoryImpl(
    documentDataSource: ref.watch(documentLocalDataSourceProvider),
    embeddingDataSource: ref.watch(embeddingLocalDataSourceProvider),
    searchDataSource: ref.watch(searchLocalDataSourceProvider),
    settingsDataSource: ref.watch(settingsLocalDataSourceProvider),
    embeddingService: ref.watch(embeddingServiceProvider),
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(ref.watch(settingsLocalDataSourceProvider));
});

final statisticsRepositoryProvider = Provider<StatisticsRepository>((ref) {
  return StatisticsRepositoryImpl(
    documentDataSource: ref.watch(documentLocalDataSourceProvider),
    searchDataSource: ref.watch(searchLocalDataSourceProvider),
  );
});

// --- Use cases -----------------------------------------------------------

final importDocumentUseCaseProvider = Provider((ref) => ImportDocumentUseCase(ref.watch(documentRepositoryProvider)));
final importFolderUseCaseProvider = Provider((ref) => ImportFolderUseCase(ref.watch(documentRepositoryProvider)));
final createNoteUseCaseProvider = Provider((ref) => CreateNoteUseCase(ref.watch(documentRepositoryProvider)));
final updateNoteUseCaseProvider = Provider((ref) => UpdateNoteUseCase(ref.watch(documentRepositoryProvider)));
final deleteDocumentUseCaseProvider = Provider((ref) => DeleteDocumentUseCase(ref.watch(documentRepositoryProvider)));
final getDocumentByIdUseCaseProvider =
    Provider((ref) => GetDocumentByIdUseCase(ref.watch(documentRepositoryProvider)));
final getRecentlyIndexedUseCaseProvider =
    Provider((ref) => GetRecentlyIndexedUseCase(ref.watch(documentRepositoryProvider)));
final getAllDocumentsUseCaseProvider =
    Provider((ref) => GetAllDocumentsUseCase(ref.watch(documentRepositoryProvider)));
final reindexAllUseCaseProvider = Provider((ref) => ReindexAllUseCase(ref.watch(documentRepositoryProvider)));
final runIncrementalIndexUseCaseProvider =
    Provider((ref) => RunIncrementalIndexUseCase(ref.watch(documentRepositoryProvider)));
final watchIndexStatusUseCaseProvider =
    Provider((ref) => WatchIndexStatusUseCase(ref.watch(documentRepositoryProvider)));

final searchDocumentsUseCaseProvider = Provider((ref) => SearchDocumentsUseCase(ref.watch(searchRepositoryProvider)));
final getRecentSearchesUseCaseProvider =
    Provider((ref) => GetRecentSearchesUseCase(ref.watch(searchRepositoryProvider)));
final saveRecentSearchUseCaseProvider =
    Provider((ref) => SaveRecentSearchUseCase(ref.watch(searchRepositoryProvider)));
final deleteRecentSearchUseCaseProvider =
    Provider((ref) => DeleteRecentSearchUseCase(ref.watch(searchRepositoryProvider)));
final clearRecentSearchesUseCaseProvider =
    Provider((ref) => ClearRecentSearchesUseCase(ref.watch(searchRepositoryProvider)));
final getSearchSuggestionsUseCaseProvider =
    Provider((ref) => GetSearchSuggestionsUseCase(ref.watch(searchRepositoryProvider)));

final getSettingsUseCaseProvider = Provider((ref) => GetSettingsUseCase(ref.watch(settingsRepositoryProvider)));
final updateSettingsUseCaseProvider = Provider((ref) => UpdateSettingsUseCase(ref.watch(settingsRepositoryProvider)));

final getStatisticsUseCaseProvider = Provider((ref) => GetStatisticsUseCase(ref.watch(statisticsRepositoryProvider)));
