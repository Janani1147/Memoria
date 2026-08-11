import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/repositories/document_repository.dart';

class CreateNoteUseCase {
  const CreateNoteUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<DocumentEntity>> call({required String title, required String content}) {
    return _repository.createNote(title: title, content: content);
  }
}

class UpdateNoteUseCase {
  const UpdateNoteUseCase(this._repository);

  final DocumentRepository _repository;

  Future<Result<DocumentEntity>> call({
    required String id,
    required String title,
    required String content,
  }) {
    return _repository.updateNote(id: id, title: title, content: content);
  }
}
