import 'dart:io';

import 'package:memoria/core/constants/app_constants.dart';
import 'package:memoria/core/error/exceptions.dart';
import 'package:memoria/core/utils/hash_util.dart';
import 'package:memoria/core/utils/text_cleaner.dart';
import 'package:memoria/data/services/embedding_service.dart';
import 'package:memoria/data/services/ocr_service.dart';
import 'package:memoria/data/services/pdf_service.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/embedding_entity.dart';
import 'package:path/path.dart' as p;

class IndexedDocumentData {
  const IndexedDocumentData({required this.document, required this.embeddings});

  final DocumentEntity document;
  final List<EmbeddingEntity> embeddings;
}

/// Runs the full pipeline described in the spec end to end for one file:
/// Import → OCR/extract → clean → chunk → embed → (caller stores) result.
///
/// This is deliberately storage-agnostic: it returns plain entities and
/// lets the repository decide how to persist them, so the same pipeline
/// serves manual imports, folder imports, and background incremental
/// indexing identically.
class IndexingService {
  IndexingService({
    required OcrService ocrService,
    required PdfService pdfService,
    required EmbeddingService embeddingService,
  })  : _ocrService = ocrService,
        _pdfService = pdfService,
        _embeddingService = embeddingService;

  final OcrService _ocrService;
  final PdfService _pdfService;
  final EmbeddingService _embeddingService;

  Future<IndexedDocumentData> indexFile({
    required String id,
    required String path,
    required DocumentType type,
    String? existingTitle,
    DateTime? existingCreatedDate,
  }) async {
    final file = File(path);
    if (!await file.exists()) {
      throw const FileMissingException();
    }

    String rawText;
    switch (type) {
      case DocumentType.pdf:
        final extraction = await _pdfService.extractText(path);
        rawText = extraction.text;
        break;
      case DocumentType.image:
      case DocumentType.screenshot:
        rawText = await _ocrService.recognizeImageFile(path);
        break;
      case DocumentType.note:
        rawText = await file.readAsString();
        break;
    }

    final stat = await file.stat();
    String hash;
    try {
      hash = await HashUtil.sha256OfFile(file);
    } on FileSystemException catch (e) {
      if (e.osError?.errorCode == 28 /* ENOSPC */) {
        throw const StorageFullException();
      }
      rethrow;
    }

    // Notes are user-typed, not OCR noise — preserve punctuation/paragraphs
    // in what gets stored and re-displayed; only OCR/PDF text gets the full
    // noise-stripping pass.
    final cleanedText = type == DocumentType.note ? TextCleaner.forNote(rawText) : TextCleaner.clean(rawText);
    final title = existingTitle ?? p.basenameWithoutExtension(path);

    final embeddingInputs = TextCleaner.chunk(
      TextCleaner.forEmbedding(cleanedText),
      AppConstants.maxEmbeddingInputChars,
    );
    // Always-searchable fallback: a document with no extractable body text
    // (e.g. a blank scanned page) should still be findable by title.
    if (embeddingInputs.isEmpty) {
      embeddingInputs.add(TextCleaner.forEmbedding(title));
    }

    final embeddings = <EmbeddingEntity>[];
    for (var i = 0; i < embeddingInputs.length; i++) {
      final vector = await _embeddingService.embed(embeddingInputs[i]);
      embeddings.add(EmbeddingEntity(
        id: '$id-chunk-$i',
        documentId: id,
        vector: vector,
        chunkIndex: i,
        chunkText: embeddingInputs[i],
      ));
    }

    final now = DateTime.now();
    final document = DocumentEntity(
      id: id,
      title: title,
      path: path,
      type: type,
      createdDate: existingCreatedDate ?? now,
      modifiedDate: stat.modified,
      ocrText: cleanedText,
      hash: hash,
      sizeBytes: stat.size,
      indexedAt: now,
    );

    return IndexedDocumentData(document: document, embeddings: embeddings);
  }
}
