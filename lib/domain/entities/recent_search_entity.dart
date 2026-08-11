class RecentSearchEntity {
  const RecentSearchEntity({
    required this.id,
    required this.query,
    required this.searchedAt,
    required this.resultCount,
  });

  final int id;
  final String query;
  final DateTime searchedAt;
  final int resultCount;
}
