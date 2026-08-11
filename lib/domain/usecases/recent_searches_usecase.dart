import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/recent_search_entity.dart';
import 'package:memoria/domain/repositories/search_repository.dart';

class GetRecentSearchesUseCase {
  const GetRecentSearchesUseCase(this._repository);

  final SearchRepository _repository;

  Future<Result<List<RecentSearchEntity>>> call({int limit = 20}) {
    return _repository.getRecentSearches(limit: limit);
  }
}

class SaveRecentSearchUseCase {
  const SaveRecentSearchUseCase(this._repository);

  final SearchRepository _repository;

  Future<Result<void>> call(String query, int resultCount) {
    return _repository.saveSearch(query, resultCount);
  }
}

class DeleteRecentSearchUseCase {
  const DeleteRecentSearchUseCase(this._repository);

  final SearchRepository _repository;

  Future<Result<void>> call(int id) {
    return _repository.deleteRecentSearch(id);
  }
}

class ClearRecentSearchesUseCase {
  const ClearRecentSearchesUseCase(this._repository);

  final SearchRepository _repository;

  Future<Result<void>> call() {
    return _repository.clearRecentSearches();
  }
}

class GetSearchSuggestionsUseCase {
  const GetSearchSuggestionsUseCase(this._repository);

  final SearchRepository _repository;

  Future<Result<List<String>>> call(String partialQuery) {
    return _repository.getSuggestions(partialQuery);
  }
}
