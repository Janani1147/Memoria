import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/recent_search_entity.dart';
import 'package:memoria/domain/entities/search_result_entity.dart';

abstract interface class SearchRepository {
  /// Embeds [query] and ranks every stored document chunk by cosine
  /// similarity, returning the best-matching chunk per document.
  Future<Result<List<SearchResultEntity>>> search(
    String query, {
    DocumentType? filterType,
    int limit = 50,
  });

  Future<Result<List<RecentSearchEntity>>> getRecentSearches({int limit = 20});

  Future<Result<void>> saveSearch(String query, int resultCount);

  Future<Result<void>> deleteRecentSearch(int id);

  Future<Result<void>> clearRecentSearches();

  /// Prefix-matches against past queries and indexed document titles to
  /// power the search bar's suggestion dropdown.
  Future<Result<List<String>>> getSuggestions(String partialQuery);
}
