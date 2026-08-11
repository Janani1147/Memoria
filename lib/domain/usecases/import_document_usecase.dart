import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/repositories/document_repository.dart';

class ImportDocumentUseCase {
  const ImportDocumentUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<DocumentEntity>> call(String filePath, DocumentType type) {
    return _repository.importFile(filePath, type);
  }
}
