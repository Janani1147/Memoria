import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/domain/entities/index_status_entity.dart';
import 'package:memoria/presentation/providers/indexing_providers.dart';

/// Thin animated banner that appears only while background/foreground
/// indexing is actively running, so the user always knows indexing is
/// happening (or why it stalled) without it eating permanent screen space.
class IndexStatusBanner extends ConsumerWidget {
  const IndexStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(indexStatusStreamProvider).valueOrNull ?? const IndexStatusEntity.idle();

    final visible = status.phase != IndexingPhase.idle;

    return AnimatedSize(
      duration: AppMotion.standard,
      curve: Curves.easeOut,
      child: !visible
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: status.phase == IndexingPhase.error
                    ? Theme.of(context).colorScheme.errorContainer
                    : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  if (status.phase == IndexingPhase.error)
                    Icon(Icons.error_outline_rounded, color: Theme.of(context).colorScheme.onErrorContainer)
                  else
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        value: status.total > 0 ? status.progress : null,
                      ),
                    ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      status.phase == IndexingPhase.error
                          ? (status.errorMessage ?? 'Indexing failed')
                          : status.currentFileName != null
                              ? 'Indexing "${status.currentFileName}"…'
                              : 'Indexing your documents…',
                      style: Theme.of(context).textTheme.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
