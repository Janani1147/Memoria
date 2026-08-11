import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/utils/result.dart';
import 'package:memoria/data/datasources/local/document_local_datasource.dart';
import 'package:memoria/data/datasources/local/search_local_datasource.dart';
import 'package:memoria/domain/entities/statistics_entity.dart';
import 'package:memoria/domain/repositories/statistics_repository.dart';

class StatisticsRepositoryImpl implements StatisticsRepository {
  StatisticsRepositoryImpl({
    required DocumentLocalDataSource documentDataSource,
    required SearchLocalDataSource searchDataSource,
  })  : _documentDataSource = documentDataSource,
        _searchDataSource = searchDataSource;

  final DocumentLocalDataSource _documentDataSource;
  final SearchLocalDataSource _searchDataSource;

  @override
  Future<Result<StatisticsEntity>> getStatistics() async {
    try {
      final totalDocuments = await _documentDataSource.getTotalCount();
      final countByType = await _documentDataSource.getCountsByType();
      final totalSizeBytes = await _documentDataSource.getTotalSizeBytes();
      final lastIndexedAt = await _documentDataSource.getLastIndexedAt();
      // getRecent with a generous cap doubles as a total-searches count; the
      // recent_searches table itself is capped at maxRecentSearches, which
      // is the intentional bound described in DATABASE_SCHEMA.md.
      final totalSearches = (await _searchDataSource.getRecent(limit: 1000)).length;

      return Result.ok(StatisticsEntity(
        totalDocuments: totalDocuments,
        countByType: countByType,
        totalSizeBytes: totalSizeBytes,
        totalSearches: totalSearches,
        lastIndexedAt: lastIndexedAt,
      ));
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }
}
