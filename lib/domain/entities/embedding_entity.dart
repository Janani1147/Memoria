/// One semantic vector for a chunk of a document's text. Long documents are
/// split into multiple chunks/embeddings by [TextCleaner.chunk]; search
/// scores a document by its single best-matching chunk.
class EmbeddingEntity {
  const EmbeddingEntity({
    required this.id,
    required this.documentId,
    required this.vector,
    required this.chunkIndex,
    required this.chunkText,
  });

  final String id;
  final String documentId;
  final List<double> vector;
  final int chunkIndex;
  final String chunkText;
}
