import 'package:memoria/domain/entities/document_entity.dart';

class SearchResultEntity {
  const SearchResultEntity({
    required this.document,
    required this.score,
    required this.matchedSnippet,
  });

  final DocumentEntity document;

  /// Cosine similarity in `[0, 1]`, highest-scoring chunk for this document.
  final double score;

  /// Short excerpt of the matched chunk, used by the UI to highlight why
  /// this result matched the query.
  final String matchedSnippet;
}
