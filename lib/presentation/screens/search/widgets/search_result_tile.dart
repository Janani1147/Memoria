import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/domain/entities/search_result_entity.dart';
import 'package:memoria/presentation/widgets/common/app_card.dart';
import 'package:memoria/presentation/widgets/common/document_type_icon.dart';
import 'package:memoria/presentation/widgets/common/match_score_badge.dart';
import 'package:memoria/presentation/widgets/document_thumbnail.dart';

class SearchResultTile extends StatelessWidget {
  const SearchResultTile({super.key, required this.result, required this.onTap});

  final SearchResultEntity result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final document = result.document;
    final style = documentTypeStyle(document.type);

    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DocumentThumbnail(document: document, size: 56),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        document.title,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    MatchScoreBadge(score: result.score),
                  ],
                ),
                const SizedBox(height: 4),
                Text(style.label, style: theme.textTheme.labelMedium),
                if (result.matchedSnippet.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    result.matchedSnippet,
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
