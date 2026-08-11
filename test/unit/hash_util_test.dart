import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/core/utils/hash_util.dart';

void main() {
  group('HashUtil.sha256OfString', () {
    test('is deterministic for the same input', () {
      final a = HashUtil.sha256OfString('/storage/emulated/0/Documents/receipt.pdf');
      final b = HashUtil.sha256OfString('/storage/emulated/0/Documents/receipt.pdf');
      expect(a, b);
    });

    test('differs for different input', () {
      final a = HashUtil.sha256OfString('file-a.pdf');
      final b = HashUtil.sha256OfString('file-b.pdf');
      expect(a, isNot(b));
    });

    test('produces a 64-character hex digest', () {
      final hash = HashUtil.sha256OfString('memoria');
      expect(hash.length, 64);
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(hash), isTrue);
    });
  });
}
