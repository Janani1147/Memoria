import 'dart:math' as math;
import 'dart:typed_data';

/// Cosine similarity over dense embedding vectors — the core ranking
/// primitive for semantic search. Kept as a small, independently testable
/// pure function per the project's explicit "Cosine Similarity" component.
class CosineSimilarity {
  CosineSimilarity._();

  /// Returns a value in `[-1, 1]` (in practice `[0, 1]` for the
  /// non-negative-ish embedding spaces MediaPipe text embedders produce).
  /// Returns 0 for degenerate (zero-length or all-zero) vectors instead of
  /// throwing, since a document with an empty embedding should simply rank
  /// last rather than crash the search pipeline.
  static double compute(List<double> a, List<double> b) {
    final length = math.min(a.length, b.length);
    if (length == 0) return 0;

    var dot = 0.0;
    var normA = 0.0;
    var normB = 0.0;
    for (var i = 0; i < length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    if (normA == 0 || normB == 0) return 0;
    return dot / (math.sqrt(normA) * math.sqrt(normB));
  }

  static double computeFloat32(Float32List a, Float32List b) {
    final length = math.min(a.length, b.length);
    if (length == 0) return 0;

    var dot = 0.0;
    var normA = 0.0;
    var normB = 0.0;
    for (var i = 0; i < length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    if (normA == 0 || normB == 0) return 0;
    return dot / (math.sqrt(normA) * math.sqrt(normB));
  }
}
