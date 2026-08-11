import 'dart:io';

import 'package:memoria/core/error/exceptions.dart';
import 'package:memoria/data/services/ocr_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfExtractionResult {
  const PdfExtractionResult({required this.text, required this.pageCount, required this.wasScanned});

  final String text;
  final int pageCount;

  /// True if the PDF had no extractable text layer and every page had to
  /// go through OCR instead (spec: "If scanned PDF → run OCR page by page").
  final bool wasScanned;
}

class PdfService {
  PdfService(this._ocrService);

  final OcrService _ocrService;

  Future<PdfExtractionResult> extractText(String pdfPath) async {
    final file = File(pdfPath);
    if (!await file.exists()) {
      throw const FileMissingException();
    }

    late final PdfDocument document;
    late final int pageCount;
    final buffer = StringBuffer();
    var hasTextLayer = false;

    try {
      final bytes = await file.readAsBytes();
      document = PdfDocument(inputBytes: bytes);
      pageCount = document.pages.count;
      final extractor = PdfTextExtractor(document);
      for (var i = 0; i < pageCount; i++) {
        final pageText = extractor.extractText(startPageIndex: i, endPageIndex: i);
        if (pageText.trim().isNotEmpty) {
          hasTextLayer = true;
          buffer.writeln(pageText);
        }
      }
      document.dispose();
    } catch (e) {
      throw CorruptedPdfException('Unable to read PDF at $pdfPath: $e');
    }

    if (hasTextLayer) {
      return PdfExtractionResult(text: buffer.toString(), pageCount: pageCount, wasScanned: false);
    }

    // No embedded text layer at all → treat as a scanned PDF and OCR it
    // page by page.
    final ocrText = await _ocrScannedPdf(pdfPath, pageCount);
    return PdfExtractionResult(text: ocrText, pageCount: pageCount, wasScanned: true);
  }

  Future<String> _ocrScannedPdf(String pdfPath, int pageCount) async {
    pdfx.PdfDocument? doc;
    final buffer = StringBuffer();
    final tempDir = await getTemporaryDirectory();

    try {
      doc = await pdfx.PdfDocument.openFile(pdfPath);
      for (var pageNumber = 1; pageNumber <= doc.pagesCount; pageNumber++) {
        final page = await doc.getPage(pageNumber);
        final rendered = await page.render(
          width: page.width * 2,
          height: page.height * 2,
          format: pdfx.PdfPageImageFormat.png,
        );
        await page.close();

        if (rendered == null) continue;

        final tempFile = File(p.join(tempDir.path, 'memoria_ocr_${DateTime.now().microsecondsSinceEpoch}.png'));
        await tempFile.writeAsBytes(rendered.bytes);
        try {
          final pageText = await _ocrService.recognizeImageFile(tempFile.path);
          buffer.writeln(pageText);
        } finally {
          if (await tempFile.exists()) {
            await tempFile.delete();
          }
        }
      }
    } catch (e) {
      throw CorruptedPdfException('Unable to render scanned PDF at $pdfPath for OCR: $e');
    } finally {
      await doc?.close();
    }

    return buffer.toString();
  }
}
