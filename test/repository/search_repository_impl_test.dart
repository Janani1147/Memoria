import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/data/constants/settings_keys.dart';
import 'package:memoria/data/datasources/local/document_local_datasource.dart';
import 'package:memoria/data/datasources/local/embedding_local_datasource.dart';
import 'package:memoria/data/datasources/local/search_local_datasource.dart';
import 'package:memoria/data/datasources/local/settings_local_datasource.dart';
import 'package:memoria/data/models/document_model.dart';
import 'package:memoria/data/models/embedding_model.dart';
import 'package:memoria/data/repositories/search_repository_impl.dart';
import 'package:memoria/data/services/embedding_service.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:mocktail/mocktail.dart';

class MockDocumentLocalDataSource extends Mock implements DocumentLocalDataSource {}

class MockEmbeddingLocalDataSource extends Mock implements EmbeddingLocalDataSource {}

class MockSearchLocalDataSource extends Mock implements SearchLocalDataSource {}

class MockSettingsLocalDataSource extends Mock implements SettingsLocalDataSource {}

class MockEmbeddingService extends Mock implements EmbeddingService {}

DocumentModel _document(String id, {String title = 'Doc'}) {
  final now = DateTime(2026, 1, 1);
  return DocumentModel(
    id: id,
    title: title,
    path: '/docs/$id.pdf',
    type: DocumentType.pdf,
    createdDate: now,
    modifiedDate: now,
    ocrText: '$title body text',
    hash: 'hash-$id',
    sizeBytes: 1024,
    indexedAt: now,
  );
}

EmbeddingModel _embedding(String documentId, List<double> vector, {String chunkText = 'chunk'}) {
  return EmbeddingModel(
    id: '$documentId-0',
    documentId: documentId,
    vector: vector,
    chunkIndex: 0,
    chunkText: chunkText,
  );
}

void main() {
  late MockDocumentLocalDataSource documentDataSource;
  late MockEmbeddingLocalDataSource embeddingDataSource;
  late MockSearchLocalDataSource searchDataSource;
  late MockSettingsLocalDataSource settingsDataSource;
  late MockEmbeddingService embeddingService;
  late SearchRepositoryImpl repository;

  setUp(() {
    documentDataSource = MockDocumentLocalDataSource();
    embeddingDataSource = MockEmbeddingLocalDataSource();
    searchDataSource = MockSearchLocalDataSource();
    settingsDataSource = MockSettingsLocalDataSource();
    embeddingService = MockEmbeddingService();

    repository = SearchRepositoryImpl(
      documentDataSource: documentDataSource,
      embeddingDataSource: embeddingDataSource,
      searchDataSource: searchDataSource,
      settingsDataSource: settingsDataSource,
      embeddingService: embeddingService,
    );

    when(() => settingsDataSource.getAll()).thenAnswer(
      (_) async => {SettingsKeys.minSimilarityPercent: '15'},
    );
  });

  group('SearchRepositoryImpl.search', () {
    test('returns an empty result without touching the embedder for a blank query', () async {
      final result = await repository.search('   ');

      expect(result.isOk, isTrue);
      expect(result.valueOrNull, isEmpty);
      verifyNever(() => embeddingService.embed(any()));
    });

    test('ranks documents by cosine similarity, best chunk per document, above threshold', () async {
      when(() => embeddingService.embed(any())).thenAnswer((_) async => [1.0, 0.0]);
      when(() => documentDataSource.getAll(filterType: null)).thenAnswer(
        (_) async => [_document('doc-high', title: 'High match'), _document('doc-low', title: 'Low match')],
      );
      when(() => embeddingDataSource.getAll()).thenAnswer(
        (_) async => [
          _embedding('doc-high', [1.0, 0.0], chunkText: 'exact match chunk'),
          _embedding('doc-low', [0.0, 1.0], chunkText: 'orthogonal chunk'),
        ],
      );

      final result = await repository.search('hostel fee receipt');

      expect(result.isOk, isTrue);
      final results = result.valueOrNull!;
      // doc-low scores 0.0 cosine similarity, below the 0.15 threshold, so
      // only the perfectly-matching document should survive.
      expect(results, hasLength(1));
      expect(results.first.document.id, 'doc-high');
      expect(results.first.score, closeTo(1.0, 1e-9));
      expect(results.first.matchedSnippet, 'exact match chunk');
    });

    test('picks the best-scoring chunk when a document has multiple embeddings', () async {
      when(() => embeddingService.embed(any())).thenAnswer((_) async => [1.0, 0.0]);
      when(() => documentDataSource.getAll(filterType: null)).thenAnswer(
        (_) async => [_document('doc-1', title: 'Multi-chunk doc')],
      );
      when(() => embeddingDataSource.getAll()).thenAnswer(
        (_) async => [
          EmbeddingModel(id: 'doc-1-0', documentId: 'doc-1', vector: [0.2, 0.98], chunkIndex: 0, chunkText: 'weak'),
          EmbeddingModel(id: 'doc-1-1', documentId: 'doc-1', vector: [1.0, 0.0], chunkIndex: 1, chunkText: 'strong'),
        ],
      );

      final result = await repository.search('query');

      final results = result.valueOrNull!;
      expect(results, hasLength(1));
      expect(results.first.matchedSnippet, 'strong');
    });

    test('filters by document type when filterType is provided', () async {
      when(() => embeddingService.embed(any())).thenAnswer((_) async => [1.0, 0.0]);
      when(() => documentDataSource.getAll(filterType: DocumentType.note)).thenAnswer(
        (_) async => [_document('note-1', title: 'A note')],
      );
      when(() => embeddingDataSource.getAll()).thenAnswer(
        (_) async => [_embedding('note-1', [1.0, 0.0])],
      );

      final result = await repository.search('query', filterType: DocumentType.note);

      expect(result.valueOrNull, hasLength(1));
      verify(() => documentDataSource.getAll(filterType: DocumentType.note)).called(1);
    });
  });

  group('SearchRepositoryImpl recent searches', () {
    test('saveSearch trims and forwards to the datasource', () async {
      when(() => searchDataSource.insertSearch('receipt', 3)).thenAnswer((_) async {});

      final result = await repository.saveSearch('  receipt  ', 3);

      expect(result.isOk, isTrue);
      verify(() => searchDataSource.insertSearch('receipt', 3)).called(1);
    });

    test('saveSearch ignores a blank query', () async {
      final result = await repository.saveSearch('   ', 0);

      expect(result.isOk, isTrue);
      verifyNever(() => searchDataSource.insertSearch(any(), any()));
    });
  });
}
