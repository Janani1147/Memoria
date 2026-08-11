import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_colors.dart';
import 'package:memoria/core/theme/app_spacing.dart';

/// Pill badge showing a search result's cosine-similarity score as a
/// percentage, colored on a low→high gradient so scan-reading a results
/// list communicates match quality at a glance.
class MatchScoreBadge extends StatelessWidget {
  const MatchScoreBadge({super.key, required this.score});

  /// Cosine similarity in `[0, 1]`.
  final double score;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.matchScoreColor(score, Theme.of(context).brightness);
    final percent = (score.clamp(0.0, 1.0) * 100).round();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '$percent% match',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
