import 'package:memoria/core/constants/app_constants.dart';
import 'package:memoria/core/error/exceptions.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/utils/cosine_similarity.dart';
import 'package:memoria/core/utils/result.dart';
import 'package:memoria/core/utils/text_cleaner.dart';
import 'package:memoria/data/constants/settings_keys.dart';
import 'package:memoria/data/datasources/local/document_local_datasource.dart';
import 'package:memoria/data/datasources/local/embedding_local_datasource.dart';
import 'package:memoria/data/datasources/local/search_local_datasource.dart';
import 'package:memoria/data/datasources/local/settings_local_datasource.dart';
import 'package:memoria/data/services/embedding_service.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/recent_search_entity.dart';
import 'package:memoria/domain/entities/search_result_entity.dart';
import 'package:memoria/domain/repositories/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  SearchRepositoryImpl({
    required DocumentLocalDataSource documentDataSource,
    required EmbeddingLocalDataSource embeddingDataSource,
    required SearchLocalDataSource searchDataSource,
    required SettingsLocalDataSource settingsDataSource,
    required EmbeddingService embeddingService,
  })  : _documentDataSource = documentDataSource,
        _embeddingDataSource = embeddingDataSource,
        _searchDataSource = searchDataSource,
        _settingsDataSource = settingsDataSource,
        _embeddingService = embeddingService;

  final DocumentLocalDataSource _documentDataSource;
  final EmbeddingLocalDataSource _embeddingDataSource;
  final SearchLocalDataSource _searchDataSource;
  final SettingsLocalDataSource _settingsDataSource;
  final EmbeddingService _embeddingService;

  Future<double> _minSimilarityThreshold() async {
    final settings = await _settingsDataSource.getAll();
    final percent = int.tryParse(settings[SettingsKeys.minSimilarityPercent] ?? '');
    if (percent == null) return AppConstants.minSimilarityThreshold;
    return percent / 100;
  }

  @override
  Future<Result<List<SearchResultEntity>>> search(
    String query, {
    DocumentType? filterType,
    int limit = AppConstants.maxSearchResults,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const Result.ok([]);
    }

    try {
      final queryVector = await _embeddingService.embed(TextCleaner.forEmbedding(trimmed));

      final documents = await _documentDataSource.getAll(filterType: filterType);
      if (documents.isEmpty) {
        return const Result.ok([]);
      }
      final documentsById = {for (final d in documents) d.id: d};

      final allEmbeddings = await _embeddingDataSource.getAll();
      final minSimilarity = await _minSimilarityThreshold();

      // Best-scoring chunk per document.
      final bestScoreByDocument = <String, double>{};
      final bestSnippetByDocument = <String, String>{};

      for (final embedding in allEmbeddings) {
        final document = documentsById[embedding.documentId];
        if (document == null) continue; // filtered out by type, or orphaned row

        final score = CosineSimilarity.compute(queryVector, embedding.vector);
        final currentBest = bestScoreByDocument[embedding.documentId];
        if (currentBest == null || score > currentBest) {
          bestScoreByDocument[embedding.documentId] = score;
          bestSnippetByDocument[embedding.documentId] = embedding.chunkText;
        }
      }

      final results = bestScoreByDocument.entries
          .where((e) => e.value >= minSimilarity)
          .map((e) {
            final document = documentsById[e.key]!;
            return SearchResultEntity(
              document: document.toEntity(),
              score: e.value,
              matchedSnippet: _snippet(bestSnippetByDocument[e.key] ?? document.ocrText),
            );
          })
          .toList()
        ..sort((a, b) => b.score.compareTo(a.score));

      return Result.ok(results.take(limit).toList());
    } on MemoriaException catch (e) {
      return Result.err(Failure.fromException(e));
    }
  }

  String _snippet(String text, {int maxLength = 180}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength).trim()}…';
  }

  @override
  Future<Result<List<RecentSearchEntity>>> getRecentSearches({int limit = 20}) async {
    try {
      final models = await _searchDataSource.getRecent(limit: limit);
      return Result.ok(models.map((m) => m.toEntity()).toList());
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<void>> saveSearch(String query, int resultCount) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const Result.ok(null);
    try {
      await _searchDataSource.insertSearch(trimmed, resultCount);
      return const Result.ok(null);
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<void>> deleteRecentSearch(int id) async {
    try {
      await _searchDataSource.deleteById(id);
      return const Result.ok(null);
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<void>> clearRecentSearches() async {
    try {
      await _searchDataSource.clear();
      return const Result.ok(null);
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<List<String>>> getSuggestions(String partialQuery) async {
    final trimmed = partialQuery.trim();
    if (trimmed.isEmpty) return const Result.ok([]);
    try {
      final historySuggestions = await _searchDataSource.suggestFromHistory(
        trimmed,
        limit: AppConstants.maxSearchSuggestions,
      );

      final allDocuments = await _documentDataSource.getAll();
      final titleSuggestions = allDocuments
          .where((d) => d.title.toLowerCase().contains(trimmed.toLowerCase()))
          .map((d) => d.title)
          .take(AppConstants.maxSearchSuggestions);

      final combined = <String>{...historySuggestions, ...titleSuggestions};
      return Result.ok(combined.take(AppConstants.maxSearchSuggestions).toList());
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }
}
