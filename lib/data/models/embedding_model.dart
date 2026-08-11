import 'dart:typed_data';

import 'package:memoria/core/constants/db_constants.dart';
import 'package:memoria/core/utils/vector_codec.dart';
import 'package:memoria/domain/entities/embedding_entity.dart';

class EmbeddingModel {
  const EmbeddingModel({
    required this.id,
    required this.documentId,
    required this.vector,
    required this.chunkIndex,
    required this.chunkText,
  });

  final String id;
  final String documentId;
  final List<double> vector;
  final int chunkIndex;
  final String chunkText;

  factory EmbeddingModel.fromEntity(EmbeddingEntity entity) {
    return EmbeddingModel(
      id: entity.id,
      documentId: entity.documentId,
      vector: entity.vector,
      chunkIndex: entity.chunkIndex,
      chunkText: entity.chunkText,
    );
  }

  EmbeddingEntity toEntity() {
    return EmbeddingEntity(
      id: id,
      documentId: documentId,
      vector: vector,
      chunkIndex: chunkIndex,
      chunkText: chunkText,
    );
  }

  Map<String, Object?> toMap() {
    return {
      DbConstants.colEmbeddingId: id,
      DbConstants.colDocumentId: documentId,
      DbConstants.colVector: VectorCodec.encode(vector),
      DbConstants.colDimension: vector.length,
      DbConstants.colChunkIndex: chunkIndex,
      DbConstants.colChunkText: chunkText,
    };
  }

  factory EmbeddingModel.fromMap(Map<String, Object?> map) {
    return EmbeddingModel(
      id: map[DbConstants.colEmbeddingId] as String,
      documentId: map[DbConstants.colDocumentId] as String,
      vector: VectorCodec.decode(map[DbConstants.colVector] as Uint8List),
      chunkIndex: map[DbConstants.colChunkIndex] as int,
      chunkText: map[DbConstants.colChunkText] as String,
    );
  }
}
