import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_theme_extensions.dart';
import 'package:memoria/domain/entities/document_type.dart';

class DocumentTypeStyle {
  const DocumentTypeStyle(this.icon, this.label);
  final IconData icon;
  final String label;
}

DocumentTypeStyle documentTypeStyle(DocumentType type) {
  return switch (type) {
    DocumentType.pdf => const DocumentTypeStyle(Icons.picture_as_pdf_rounded, 'PDF'),
    DocumentType.image => const DocumentTypeStyle(Icons.image_rounded, 'Image'),
    DocumentType.screenshot => const DocumentTypeStyle(Icons.screenshot_rounded, 'Screenshot'),
    DocumentType.note => const DocumentTypeStyle(Icons.sticky_note_2_rounded, 'Note'),
  };
}

/// Rounded-square glyph used as a stand-in thumbnail wherever a real
/// image/PDF-page preview isn't available yet or doesn't apply (notes).
class DocumentTypeIcon extends StatelessWidget {
  const DocumentTypeIcon({super.key, required this.type, this.size = 48});

  final DocumentType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = documentTypeStyle(type);
    final colors = [
      Theme.of(context).colorScheme.primary,
      context.semanticColors.accent,
      context.semanticColors.success,
      Theme.of(context).colorScheme.secondary,
    ];
    final color = colors[type.index % colors.length];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(style.icon, color: color, size: size * 0.5),
    );
  }
}
