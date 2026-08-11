import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/core/navigation/app_router.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/presentation/providers/statistics_providers.dart';
import 'package:memoria/presentation/widgets/common/animated_counter.dart';
import 'package:memoria/presentation/widgets/common/app_card.dart';

class StatisticsSummaryCard extends ConsumerWidget {
  const StatisticsSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statisticsProvider).valueOrNull;
    final theme = Theme.of(context);

    return AppCard(
      onTap: () => context.push(AppRoutes.statistics),
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              label: 'Documents',
              value: stats?.totalDocuments ?? 0,
              icon: Icons.description_outlined,
            ),
          ),
          Container(width: 1, height: 40, color: theme.colorScheme.outline),
          Expanded(
            child: _Stat(
              label: 'Searches',
              value: stats?.totalSearches ?? 0,
              icon: Icons.manage_search_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon});

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedCounter(value: value, style: theme.textTheme.titleLarge),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        ),
      ],
    );
  }
}
