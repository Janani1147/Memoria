import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/core/utils/vector_codec.dart';

void main() {
  group('VectorCodec', () {
    test('round-trips a vector through encode/decode', () {
      final original = [0.1, -0.5, 3.25, 0.0, 100.75];
      final bytes = VectorCodec.encode(original);
      final decoded = VectorCodec.decode(bytes);

      expect(decoded.length, original.length);
      for (var i = 0; i < original.length; i++) {
        expect(decoded[i], closeTo(original[i], 1e-6));
      }
    });

    test('encodes 4 bytes per dimension (float32)', () {
      final bytes = VectorCodec.encode([1.0, 2.0, 3.0]);
      expect(bytes.lengthInBytes, 12);
    });

    test('round-trips an empty vector', () {
      expect(VectorCodec.decode(VectorCodec.encode([])), <double>[]);
    });
  });
}
