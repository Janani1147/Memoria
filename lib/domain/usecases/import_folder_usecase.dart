import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/repositories/document_repository.dart';

class ImportFolderUseCase {
  const ImportFolderUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<List<DocumentEntity>>> call(String folderPath) {
    return _repository.importFolder(folderPath);
  }
}
