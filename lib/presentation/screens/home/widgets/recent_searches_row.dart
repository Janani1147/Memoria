import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/core/navigation/app_router.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/presentation/providers/search_providers.dart';

class RecentSearchesRow extends ConsumerWidget {
  const RecentSearchesRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    if (recent.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent searches', style: Theme.of(context).textTheme.titleLarge),
            TextButton(
              onPressed: () => ref.read(recentSearchesProvider.notifier).clear(),
              child: const Text('Clear'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final search in recent)
              InputChip(
                label: Text(search.query),
                avatar: const Icon(Icons.history_rounded, size: 18),
                onPressed: () => context.push('${AppRoutes.search}?q=${Uri.encodeQueryComponent(search.query)}'),
                onDeleted: () => ref.read(recentSearchesProvider.notifier).delete(search.id),
              ),
          ],
        ),
      ],
    );
  }
}
