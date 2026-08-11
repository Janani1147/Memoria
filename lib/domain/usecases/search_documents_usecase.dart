import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/search_result_entity.dart';
import 'package:memoria/domain/repositories/search_repository.dart';

class SearchDocumentsUseCase {
  const SearchDocumentsUseCase(this._repository);

  final SearchRepository _repository;

  Future<Result<List<SearchResultEntity>>> call(
    String query, {
    DocumentType? filterType,
    int limit = 50,
  }) {
    return _repository.search(query, filterType: filterType, limit: limit);
  }
}
