/// Exceptions thrown by the data layer (datasources/services). Each maps
/// 1:1 to a [Failure] via [Failure.fromException] so the domain/presentation
/// layers never need to know about datasource-level implementation details.
sealed class MemoriaException implements Exception {
  const MemoriaException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PermissionDeniedException extends MemoriaException {
  const PermissionDeniedException([super.message = 'Permission was denied for this operation.']);
}

class OcrFailedException extends MemoriaException {
  const OcrFailedException([super.message = 'Text recognition failed for this file.']);
}

class EmbeddingFailedException extends MemoriaException {
  const EmbeddingFailedException([super.message = 'Failed to generate a semantic embedding.']);
}

class ModelNotFoundException extends MemoriaException {
  const ModelNotFoundException([
    super.message =
        'The on-device semantic search model is not installed. See assets/models/README.md.',
  ]);
}

class CorruptedPdfException extends MemoriaException {
  const CorruptedPdfException([super.message = 'This PDF could not be read; it may be corrupted or encrypted.']);
}

class StorageFullException extends MemoriaException {
  const StorageFullException([super.message = 'Not enough free storage to complete this operation.']);
}

class FileMissingException extends MemoriaException {
  const FileMissingException([super.message = 'The referenced file no longer exists on disk.']);
}

class DatabaseException extends MemoriaException {
  const DatabaseException([super.message = 'A local database error occurred.']);
}

class UnsupportedFileTypeException extends MemoriaException {
  const UnsupportedFileTypeException([super.message = 'This file type is not supported.']);
}
