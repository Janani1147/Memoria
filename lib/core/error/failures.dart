import 'package:memoria/core/error/exceptions.dart';

/// Domain/presentation-facing error type. The data layer only ever throws
/// [MemoriaException]s; repositories catch those and convert them to a
/// [Failure] carried inside a [Result], so nothing above the data layer
/// needs to know about datasource internals or do try/catch on I/O calls.
sealed class Failure {
  const Failure(this.message);

  final String message;

  factory Failure.fromException(MemoriaException exception) {
    return switch (exception) {
      PermissionDeniedException() => PermissionFailure(exception.message),
      OcrFailedException() => OcrFailure(exception.message),
      EmbeddingFailedException() => EmbeddingFailure(exception.message),
      ModelNotFoundException() => ModelNotFoundFailure(exception.message),
      CorruptedPdfException() => CorruptedPdfFailure(exception.message),
      StorageFullException() => StorageFullFailure(exception.message),
      FileMissingException() => FileMissingFailure(exception.message),
      DatabaseException() => DatabaseFailure(exception.message),
      UnsupportedFileTypeException() => UnsupportedFileTypeFailure(exception.message),
    };
  }

  @override
  String toString() => message;
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permission was denied for this operation.']);
}

class OcrFailure extends Failure {
  const OcrFailure([super.message = 'Text recognition failed for this file.']);
}

class EmbeddingFailure extends Failure {
  const EmbeddingFailure([super.message = 'Failed to generate a semantic embedding.']);
}

class ModelNotFoundFailure extends Failure {
  const ModelNotFoundFailure([
    super.message = 'The on-device semantic search model is not installed. See assets/models/README.md.',
  ]);
}

class CorruptedPdfFailure extends Failure {
  const CorruptedPdfFailure([super.message = 'This PDF could not be read; it may be corrupted or encrypted.']);
}

class StorageFullFailure extends Failure {
  const StorageFullFailure([super.message = 'Not enough free storage to complete this operation.']);
}

class FileMissingFailure extends Failure {
  const FileMissingFailure([super.message = 'The referenced file no longer exists on disk.']);
}

class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = 'A local database error occurred.']);
}

class UnsupportedFileTypeFailure extends Failure {
  const UnsupportedFileTypeFailure([super.message = 'This file type is not supported.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong.']);
}
