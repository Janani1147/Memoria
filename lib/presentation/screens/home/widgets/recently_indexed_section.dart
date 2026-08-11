import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/navigation/app_router.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/presentation/providers/document_providers.dart';
import 'package:memoria/presentation/widgets/common/empty_state_view.dart';
import 'package:memoria/presentation/widgets/common/error_state_view.dart';
import 'package:memoria/presentation/widgets/common/loading_skeleton.dart';
import 'package:memoria/presentation/widgets/document_list_tile.dart';

class RecentlyIndexedSection extends ConsumerWidget {
  const RecentlyIndexedSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(recentlyIndexedProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recently indexed', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        documentsAsync.when(
          loading: () => const Column(
            children: [
              DocumentCardSkeleton(),
              SizedBox(height: AppSpacing.sm),
              DocumentCardSkeleton(),
            ],
          ),
          error: (error, _) => ErrorStateView(
            failure: error is Failure ? error : const UnknownFailure('Could not load recent documents.'),
            onRetry: () => ref.invalidate(recentlyIndexedProvider),
          ),
          data: (documents) {
            if (documents.isEmpty) {
              return const EmptyStateView(
                icon: Icons.inbox_outlined,
                title: 'Nothing indexed yet',
                message: 'Import a PDF, a photo, or a screenshot to start building your searchable archive.',
              );
            }
            return Column(
              children: [
                for (final document in documents) ...[
                  DocumentListTile(
                    document: document,
                    onTap: () => context.push('${AppRoutes.document}?id=${document.id}'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
