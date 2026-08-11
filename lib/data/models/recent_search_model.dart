import 'package:memoria/core/constants/db_constants.dart';
import 'package:memoria/domain/entities/recent_search_entity.dart';

class RecentSearchModel {
  const RecentSearchModel({
    required this.id,
    required this.query,
    required this.searchedAt,
    required this.resultCount,
  });

  final int id;
  final String query;
  final DateTime searchedAt;
  final int resultCount;

  RecentSearchEntity toEntity() {
    return RecentSearchEntity(id: id, query: query, searchedAt: searchedAt, resultCount: resultCount);
  }

  factory RecentSearchModel.fromMap(Map<String, Object?> map) {
    return RecentSearchModel(
      id: map[DbConstants.colSearchId] as int,
      query: map[DbConstants.colQuery] as String,
      searchedAt: DateTime.fromMillisecondsSinceEpoch(map[DbConstants.colSearchedAt] as int),
      resultCount: map[DbConstants.colResultCount] as int,
    );
  }
}
