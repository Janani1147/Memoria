import 'package:memoria/core/constants/db_constants.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/entities/document_type.dart';

class DocumentModel {
  const DocumentModel({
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
  final String ocrText;
  final String hash;
  final int sizeBytes;
  final DateTime indexedAt;

  factory DocumentModel.fromEntity(DocumentEntity entity) {
    return DocumentModel(
      id: entity.id,
      title: entity.title,
      path: entity.path,
      type: entity.type,
      createdDate: entity.createdDate,
      modifiedDate: entity.modifiedDate,
      ocrText: entity.ocrText,
      hash: entity.hash,
      sizeBytes: entity.sizeBytes,
      indexedAt: entity.indexedAt,
    );
  }

  DocumentEntity toEntity() {
    return DocumentEntity(
      id: id,
      title: title,
      path: path,
      type: type,
      createdDate: createdDate,
      modifiedDate: modifiedDate,
      ocrText: ocrText,
      hash: hash,
      sizeBytes: sizeBytes,
      indexedAt: indexedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      DbConstants.colId: id,
      DbConstants.colTitle: title,
      DbConstants.colPath: path,
      DbConstants.colType: type.storageValue,
      DbConstants.colCreatedDate: createdDate.millisecondsSinceEpoch,
      DbConstants.colModifiedDate: modifiedDate.millisecondsSinceEpoch,
      DbConstants.colOcrText: ocrText,
      DbConstants.colHash: hash,
      DbConstants.colSizeBytes: sizeBytes,
      DbConstants.colIndexedAt: indexedAt.millisecondsSinceEpoch,
    };
  }

  factory DocumentModel.fromMap(Map<String, Object?> map) {
    return DocumentModel(
      id: map[DbConstants.colId] as String,
      title: map[DbConstants.colTitle] as String,
      path: map[DbConstants.colPath] as String,
      type: DocumentType.fromStorageValue(map[DbConstants.colType] as String),
      createdDate: DateTime.fromMillisecondsSinceEpoch(map[DbConstants.colCreatedDate] as int),
      modifiedDate: DateTime.fromMillisecondsSinceEpoch(map[DbConstants.colModifiedDate] as int),
      ocrText: map[DbConstants.colOcrText] as String,
      hash: map[DbConstants.colHash] as String,
      sizeBytes: map[DbConstants.colSizeBytes] as int,
      indexedAt: DateTime.fromMillisecondsSinceEpoch(map[DbConstants.colIndexedAt] as int),
    );
  }
}
