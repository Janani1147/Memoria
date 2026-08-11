import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/core/utils/date_formatter.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/presentation/widgets/common/app_card.dart';
import 'package:memoria/presentation/widgets/common/document_type_icon.dart';
import 'package:memoria/presentation/widgets/document_thumbnail.dart';

class DocumentListTile extends StatelessWidget {
  const DocumentListTile({super.key, required this.document, required this.onTap, this.trailing});

  final DocumentEntity document;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = documentTypeStyle(document.type);

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          DocumentThumbnail(document: document, size: 52),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.title,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${style.label} · ${DateFormatter.relative(document.indexedAt)}',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
