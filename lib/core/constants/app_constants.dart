/// App-wide constants. Centralized so magic numbers/strings never drift
/// between the data, domain and presentation layers.
class AppConstants {
  AppConstants._();

  static const String appName = 'Memoria';

  // --- Embedding model -----------------------------------------------------

  /// Path relative to the Flutter `assets/` root. Must match the file the
  /// developer places per assets/models/README.md.
  static const String embeddingModelAssetPath = 'assets/models/text_embedder.tflite';

  /// Fallback vector size used only when no model has ever produced an
  /// embedding yet (e.g. sizing an empty search-bar placeholder). The real
  /// dimension is reported by the native embedder at initialization time.
  static const int fallbackEmbeddingDimension = 512;

  // --- Database --------------------------------------------------------------

  static const String databaseName = 'memoria.db';
  static const int databaseVersion = 1;

  // --- Search ------------------------------------------------------------

  /// Cosine similarity results below this score are dropped before ranking.
  static const double minSimilarityThreshold = 0.15;

  static const int maxSearchResults = 50;
  static const int maxRecentSearches = 20;
  static const int maxSearchSuggestions = 6;

  // --- Indexing ------------------------------------------------------------

  static const String periodicIndexingTaskName = 'memoria.periodic_indexing';
  static const String oneOffIndexingTaskName = 'memoria.oneoff_indexing';
  static const Duration periodicIndexingInterval = Duration(hours: 6);

  /// OCR / embedding pipeline chunk size, in characters, used to keep a
  /// single embedder inference call within a reasonable latency budget.
  static const int maxEmbeddingInputChars = 2000;

  // --- File types ------------------------------------------------------------

  static const List<String> supportedImageExtensions = ['.jpg', '.jpeg', '.png', '.webp', '.bmp'];
  static const List<String> supportedPdfExtensions = ['.pdf'];
}
