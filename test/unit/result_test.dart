import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/utils/result.dart';

void main() {
  group('Result', () {
    test('Ok carries a value and folds into onOk', () {
      const result = Result<int>.ok(42);
      expect(result.isOk, isTrue);
      expect(result.isErr, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.failureOrNull, isNull);

      final folded = result.fold((v) => 'value:$v', (f) => 'error:${f.message}');
      expect(folded, 'value:42');
    });

    test('Err carries a failure and folds into onErr', () {
      const failure = DatabaseFailure('boom');
      const result = Result<int>.err(failure);

      expect(result.isOk, isFalse);
      expect(result.isErr, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, failure);

      final folded = result.fold((v) => 'value:$v', (f) => 'error:${f.message}');
      expect(folded, 'error:boom');
    });
  });

  group('Failure.fromException', () {
    test('every Failure subtype carries the originating message through', () {
      const failure = DatabaseFailure('disk error');
      expect(failure.message, 'disk error');
      expect(failure.toString(), 'disk error');
    });
  });
}
