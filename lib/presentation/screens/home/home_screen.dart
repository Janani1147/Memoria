import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/core/navigation/app_router.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/presentation/providers/document_providers.dart';
import 'package:memoria/presentation/providers/indexing_providers.dart';
import 'package:memoria/presentation/providers/statistics_providers.dart';
import 'package:memoria/presentation/screens/home/widgets/category_chips_row.dart';
import 'package:memoria/presentation/screens/home/widgets/index_status_banner.dart';
import 'package:memoria/presentation/screens/home/widgets/recent_searches_row.dart';
import 'package:memoria/presentation/screens/home/widgets/recently_indexed_section.dart';
import 'package:memoria/presentation/screens/home/widgets/statistics_summary_card.dart';
import 'package:memoria/presentation/widgets/app_search_field.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Memoria'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Statistics',
            onPressed: () => context.push(AppRoutes.statistics),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(recentlyIndexedProvider);
          ref.invalidate(documentCountsByTypeProvider);
          ref.invalidate(statisticsProvider);
          await ref.read(runIncrementalIndexProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 96),
          children: [
            AppSearchField(
              readOnly: true,
              onTap: () => context.push(AppRoutes.search),
            ),
            const SizedBox(height: AppSpacing.md),
            const IndexStatusBanner(),
            const SizedBox(height: AppSpacing.lg),
            const RecentSearchesRow(),
            const SizedBox(height: AppSpacing.lg),
            const StatisticsSummaryCard(),
            const SizedBox(height: AppSpacing.lg),
            Text('Browse', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            CategoryChipsRow(
              onSelected: (type) => context.push('${AppRoutes.search}?type=${type?.storageValue ?? ''}'),
            ),
            const SizedBox(height: AppSpacing.lg),
            const RecentlyIndexedSection(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.import),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Import'),
      ),
    );
  }
}
