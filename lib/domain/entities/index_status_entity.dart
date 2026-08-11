enum IndexingPhase { idle, scanning, extracting, embedding, error }

/// Live progress snapshot for the background/foreground indexing pipeline,
/// surfaced on the Home screen so the user can see indexing is happening
/// (or why it stalled).
class IndexStatusEntity {
  const IndexStatusEntity({
    required this.phase,
    required this.processed,
    required this.total,
    this.currentFileName,
    this.errorMessage,
  });

  const IndexStatusEntity.idle()
      : phase = IndexingPhase.idle,
        processed = 0,
        total = 0,
        currentFileName = null,
        errorMessage = null;

  final IndexingPhase phase;
  final int processed;
  final int total;
  final String? currentFileName;
  final String? errorMessage;

  double get progress => total == 0 ? 0 : processed / total;

  IndexStatusEntity copyWith({
    IndexingPhase? phase,
    int? processed,
    int? total,
    String? currentFileName,
    String? errorMessage,
  }) {
    return IndexStatusEntity(
      phase: phase ?? this.phase,
      processed: processed ?? this.processed,
      total: total ?? this.total,
      currentFileName: currentFileName ?? this.currentFileName,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
