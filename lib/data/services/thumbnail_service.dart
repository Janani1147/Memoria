import 'dart:io';

import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart' as pdfx;

/// Resolves a displayable thumbnail path for a document:
/// - images/screenshots: the file itself (no separate thumbnail needed)
/// - PDFs: a cached PNG render of page 1
/// - notes: null (the UI shows a text-icon placeholder instead)
class ThumbnailService {
  Future<String?> getThumbnailPath(DocumentEntity document) async {
    switch (document.type) {
      case DocumentType.image:
      case DocumentType.screenshot:
        return File(document.path).existsSync() ? document.path : null;
      case DocumentType.pdf:
        return _getOrCreatePdfThumbnail(document);
      case DocumentType.note:
        return null;
    }
  }

  Future<String?> _getOrCreatePdfThumbnail(DocumentEntity document) async {
    final cacheDir = await getTemporaryDirectory();
    final thumbDir = Directory(p.join(cacheDir.path, 'thumbnails'));
    final thumbFile = File(p.join(thumbDir.path, '${document.id}.png'));

    if (await thumbFile.exists()) {
      return thumbFile.path;
    }

    pdfx.PdfDocument? doc;
    try {
      if (!await File(document.path).exists()) return null;
      doc = await pdfx.PdfDocument.openFile(document.path);
      final page = await doc.getPage(1);
      final rendered = await page.render(
        width: page.width,
        height: page.height,
        format: pdfx.PdfPageImageFormat.png,
      );
      await page.close();
      if (rendered == null) return null;

      await thumbDir.create(recursive: true);
      await thumbFile.writeAsBytes(rendered.bytes);
      return thumbFile.path;
    } catch (_) {
      return null;
    } finally {
      await doc?.close();
    }
  }
}
