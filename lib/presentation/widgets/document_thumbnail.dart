import 'dart:io';

import 'package:flutter/material.dart';
import 'package:memoria/data/services/thumbnail_service.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/presentation/widgets/common/document_type_icon.dart';

/// Renders the best available preview for a document: the image itself for
/// images/screenshots, a cached first-page render for PDFs, or a themed
/// type glyph as a fallback (and for notes, which have no visual preview).
class DocumentThumbnail extends StatelessWidget {
  const DocumentThumbnail({super.key, required this.document, this.size = 48});

  final DocumentEntity document;
  final double size;

  static final ThumbnailService _service = ThumbnailService();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _service.getThumbnailPath(document),
      builder: (context, snapshot) {
        final path = snapshot.data;
        if (snapshot.connectionState == ConnectionState.done && path != null && File(path).existsSync()) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.28),
            child: Image.file(
              File(path),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => DocumentTypeIcon(type: document.type, size: size),
            ),
          );
        }
        return DocumentTypeIcon(type: document.type, size: size);
      },
    );
  }
}
