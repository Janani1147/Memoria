import 'package:memoria/domain/entities/document_type.dart';

class StatisticsEntity {
  const StatisticsEntity({
    required this.totalDocuments,
    required this.countByType,
    required this.totalSizeBytes,
    required this.totalSearches,
    required this.lastIndexedAt,
  });

  const StatisticsEntity.empty()
      : totalDocuments = 0,
        countByType = const {},
        totalSizeBytes = 0,
        totalSearches = 0,
        lastIndexedAt = null;

  final int totalDocuments;
  final Map<DocumentType, int> countByType;
  final int totalSizeBytes;
  final int totalSearches;
  final DateTime? lastIndexedAt;
}
