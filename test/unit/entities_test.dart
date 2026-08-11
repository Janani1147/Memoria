import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/index_status_entity.dart';

void main() {
  group('DocumentType', () {
    test('storageValue and fromStorageValue round-trip for every value', () {
      for (final type in DocumentType.values) {
        expect(DocumentType.fromStorageValue(type.storageValue), type);
      }
    });

    test('fromStorageValue falls back to note for unknown values', () {
      expect(DocumentType.fromStorageValue('unknown-type'), DocumentType.note);
    });
  });

  group('IndexStatusEntity', () {
    test('idle constructor has zero progress', () {
      const status = IndexStatusEntity.idle();
      expect(status.phase, IndexingPhase.idle);
      expect(status.progress, 0);
    });

    test('progress is processed/total', () {
      const status = IndexStatusEntity(phase: IndexingPhase.embedding, processed: 3, total: 12);
      expect(status.progress, closeTo(0.25, 1e-9));
    });

    test('progress is 0 (not NaN) when total is 0', () {
      const status = IndexStatusEntity(phase: IndexingPhase.scanning, processed: 0, total: 0);
      expect(status.progress, 0);
    });

    test('copyWith overrides only the given fields', () {
      const status = IndexStatusEntity(phase: IndexingPhase.scanning, processed: 1, total: 10);
      final updated = status.copyWith(processed: 5);
      expect(updated.processed, 5);
      expect(updated.total, 10);
      expect(updated.phase, IndexingPhase.scanning);
    });
  });
}
