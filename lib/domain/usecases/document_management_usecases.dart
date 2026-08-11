import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/index_status_entity.dart';
import 'package:memoria/domain/repositories/document_repository.dart';

class DeleteDocumentUseCase {
  const DeleteDocumentUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<void>> call(String id) => _repository.deleteDocument(id);
}

class GetDocumentByIdUseCase {
  const GetDocumentByIdUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<DocumentEntity?>> call(String id) => _repository.getDocumentById(id);
}

class GetRecentlyIndexedUseCase {
  const GetRecentlyIndexedUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<List<DocumentEntity>>> call({int limit = 10}) {
    return _repository.getRecentlyIndexed(limit: limit);
  }
}

class GetAllDocumentsUseCase {
  const GetAllDocumentsUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<List<DocumentEntity>>> call({DocumentType? filterType}) {
    return _repository.getAllDocuments(filterType: filterType);
  }
}

class ReindexAllUseCase {
  const ReindexAllUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<void>> call() => _repository.reindexAll();
}

class RunIncrementalIndexUseCase {
  const RunIncrementalIndexUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<void>> call() => _repository.runIncrementalIndex();
}

class WatchIndexStatusUseCase {
  const WatchIndexStatusUseCase(this._repository);

  final DocumentRepository _repository;

  Stream<IndexStatusEntity> call() => _repository.watchIndexStatus();
}
