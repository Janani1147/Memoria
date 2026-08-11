import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/theme/app_colors.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/core/theme/app_theme_extensions.dart';
import 'package:memoria/core/utils/date_formatter.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/statistics_entity.dart';
import 'package:memoria/presentation/providers/statistics_providers.dart';
import 'package:memoria/presentation/widgets/common/animated_counter.dart';
import 'package:memoria/presentation/widgets/common/app_card.dart';
import 'package:memoria/presentation/widgets/common/document_type_icon.dart';
import 'package:memoria/presentation/widgets/common/empty_state_view.dart';
import 'package:memoria/presentation/widgets/common/error_state_view.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statisticsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorStateView(
          failure: error is Failure ? error : const UnknownFailure(),
          onRetry: () => ref.invalidate(statisticsProvider),
        ),
        data: (stats) {
          if (stats.totalDocuments == 0) {
            return const EmptyStateView(
              icon: Icons.bar_chart_rounded,
              title: 'No statistics yet',
              message: 'Import some documents to see stats about your archive.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Row(
                children: [
                  Expanded(child: _StatTile(label: 'Documents', value: stats.totalDocuments)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: _StatTile(label: 'Searches', value: stats.totalSearches)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.sd_storage_outlined),
                  title: const Text('Total indexed size'),
                  trailing: Text(_formatBytes(stats.totalSizeBytes), style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.update_rounded),
                  title: const Text('Last indexed'),
                  trailing: Text(
                    stats.lastIndexedAt != null ? DateFormatter.relative(stats.lastIndexedAt!) : '—',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('By document type', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              AppCard(child: _TypeBreakdown(stats: stats)),
            ],
          );
        },
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedCounter(value: value, style: Theme.of(context).textTheme.displaySmall),
          Text(label, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}

class _TypeBreakdown extends StatelessWidget {
  const _TypeBreakdown({required this.stats});

  final StatisticsEntity stats;

  static const _colors = [
    AppColors.primaryLight,
    AppColors.secondaryLight,
    AppColors.accentLight,
    AppColors.successLight,
  ];

  @override
  Widget build(BuildContext context) {
    final entries = DocumentType.values.map((t) => MapEntry(t, stats.countByType[t] ?? 0)).toList();
    final total = stats.totalDocuments == 0 ? 1 : stats.totalDocuments;

    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 40,
              sections: [
                for (var i = 0; i < entries.length; i++)
                  if (entries[i].value > 0)
                    PieChartSectionData(
                      value: entries[i].value.toDouble(),
                      color: _colors[i % _colors.length],
                      title: '${(entries[i].value / total * 100).round()}%',
                      radius: 42,
                      titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: _colors[i % _colors.length], shape: BoxShape.circle)),
                const SizedBox(width: AppSpacing.sm),
                Icon(documentTypeStyle(entries[i].key).icon, size: 16, color: context.semanticColors.border),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text(documentTypeStyle(entries[i].key).label)),
                Text('${entries[i].value}', style: Theme.of(context).textTheme.labelLarge),
              ],
            ),
          ),
      ],
    );
  }
}
