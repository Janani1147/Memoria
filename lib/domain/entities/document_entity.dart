import 'package:memoria/domain/entities/document_type.dart';

/// A single imported/indexed document (PDF, image, screenshot, or note).
class DocumentEntity {
  const DocumentEntity({
    required this.id,
    required this.title,
    required this.path,
    required this.type,
    required this.createdDate,
    required this.modifiedDate,
    required this.ocrText,
    required this.hash,
    required this.sizeBytes,
    required this.indexedAt,
  });

  final String id;
  final String title;
  final String path;
  final DocumentType type;
  final DateTime createdDate;
  final DateTime modifiedDate;

  /// Cleaned extracted text: OCR output for images/scanned PDFs, native
  /// text-layer extraction for digital PDFs, or the raw body for notes.
  final String ocrText;

  final String hash;
  final int sizeBytes;
  final DateTime indexedAt;

  DocumentEntity copyWith({
    String? title,
    String? path,
    DateTime? modifiedDate,
    String? ocrText,
    String? hash,
    int? sizeBytes,
    DateTime? indexedAt,
  }) {
    return DocumentEntity(
      id: id,
      title: title ?? this.title,
      path: path ?? this.path,
      type: type,
      createdDate: createdDate,
      modifiedDate: modifiedDate ?? this.modifiedDate,
      ocrText: ocrText ?? this.ocrText,
      hash: hash ?? this.hash,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      indexedAt: indexedAt ?? this.indexedAt,
    );
  }
}
