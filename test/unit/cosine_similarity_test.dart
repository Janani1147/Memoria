import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/core/utils/cosine_similarity.dart';

void main() {
  group('CosineSimilarity.compute', () {
    test('identical vectors score 1.0', () {
      final v = [1.0, 2.0, 3.0];
      expect(CosineSimilarity.compute(v, v), closeTo(1.0, 1e-9));
    });

    test('orthogonal vectors score 0.0', () {
      expect(CosineSimilarity.compute([1.0, 0.0], [0.0, 1.0]), closeTo(0.0, 1e-9));
    });

    test('opposite vectors score -1.0', () {
      expect(CosineSimilarity.compute([1.0, 0.0], [-1.0, 0.0]), closeTo(-1.0, 1e-9));
    });

    test('scaled vectors score the same as the originals', () {
      final a = [1.0, 2.0, 3.0];
      final b = [2.0, 4.0, 6.0];
      expect(CosineSimilarity.compute(a, b), closeTo(1.0, 1e-9));
    });

    test('a zero vector returns 0 instead of NaN or throwing', () {
      expect(CosineSimilarity.compute([0.0, 0.0], [1.0, 1.0]), 0.0);
    });

    test('empty vectors return 0', () {
      expect(CosineSimilarity.compute([], []), 0.0);
    });

    test('mismatched lengths compare only the overlapping prefix', () {
      final score = CosineSimilarity.compute([1.0, 0.0, 0.0], [1.0, 0.0]);
      expect(score, closeTo(1.0, 1e-9));
    });
  });
}
