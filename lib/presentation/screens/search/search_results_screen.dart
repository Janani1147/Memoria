import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/navigation/app_router.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/presentation/providers/document_providers.dart';
import 'package:memoria/presentation/providers/search_providers.dart';
import 'package:memoria/presentation/screens/search/widgets/search_filters_sheet.dart';
import 'package:memoria/presentation/screens/search/widgets/search_result_tile.dart';
import 'package:memoria/presentation/widgets/app_search_field.dart';
import 'package:memoria/presentation/widgets/common/document_type_icon.dart';
import 'package:memoria/presentation/widgets/common/empty_state_view.dart';
import 'package:memoria/presentation/widgets/common/error_state_view.dart';
import 'package:memoria/presentation/widgets/common/loading_skeleton.dart';
import 'package:memoria/presentation/widgets/document_list_tile.dart';

class SearchResultsScreen extends ConsumerStatefulWidget {
  const SearchResultsScreen({super.key, this.initialQuery = '', this.initialFilterType});

  final String initialQuery;
  final DocumentType? initialFilterType;

  @override
  ConsumerState<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialQuery);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(searchNotifierProvider.notifier);
      if (widget.initialFilterType != null) {
        notifier.setFilter(widget.initialFilterType);
      }
      if (widget.initialQuery.isNotEmpty) {
        notifier.search(widget.initialQuery);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppSearchField(
          controller: _controller,
          autofocus: widget.initialQuery.isEmpty,
          onSubmitted: (value) => ref.read(searchNotifierProvider.notifier).search(value),
          onChanged: (value) => setState(() {}),
          trailing: IconButton(
            icon: Badge(
              isLabelVisible: state.filterType != null,
              child: const Icon(Icons.tune_rounded),
            ),
            onPressed: () async {
              final selected = await showSearchFiltersSheet(context, state.filterType);
              await ref.read(searchNotifierProvider.notifier).setFilter(selected);
            },
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: _buildBody(context, state),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SearchState state) {
    if (state.query.trim().isEmpty) {
      if (state.filterType != null) {
        return _BrowseByType(type: state.filterType!);
      }
      return const _SearchTips();
    }

    switch (state.status) {
      case SearchStatus.loading:
        return ListView(
          children: const [
            SizedBox(height: AppSpacing.sm),
            DocumentCardSkeleton(),
            SizedBox(height: AppSpacing.sm),
            DocumentCardSkeleton(),
            SizedBox(height: AppSpacing.sm),
            DocumentCardSkeleton(),
          ],
        );
      case SearchStatus.error:
        return ErrorStateView(
          failure: state.failure ?? const UnknownFailure('Search failed.'),
          onRetry: () => ref.read(searchNotifierProvider.notifier).search(state.query),
        );
      case SearchStatus.success:
        if (state.results.isEmpty) {
          return EmptyStateView(
            icon: Icons.search_off_rounded,
            title: 'No matches for "${state.query}"',
            message: 'Try a different phrase, or check the Statistics screen to see what has been indexed.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          itemCount: state.results.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final result = state.results[index];
            return SearchResultTile(
              result: result,
              onTap: () => context.push('${AppRoutes.document}?id=${result.document.id}'),
            );
          },
        );
      case SearchStatus.idle:
        return const SizedBox.shrink();
    }
  }
}

class _SearchTips extends StatelessWidget {
  const _SearchTips();

  @override
  Widget build(BuildContext context) {
    return const EmptyStateView(
      icon: Icons.travel_explore_rounded,
      title: 'Search in plain language',
      message: 'Try "hostel fee receipt", "internship documents", or "exam timetable".',
    );
  }
}

class _BrowseByType extends ConsumerWidget {
  const _BrowseByType({required this.type});

  final DocumentType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(allDocumentsProvider(type));
    final style = documentTypeStyle(type);

    return documentsAsync.when(
      loading: () => ListView(
        children: const [DocumentCardSkeleton(), SizedBox(height: AppSpacing.sm), DocumentCardSkeleton()],
      ),
      error: (error, _) => ErrorStateView(
        failure: error is Failure ? error : const UnknownFailure(),
        onRetry: () => ref.invalidate(allDocumentsProvider(type)),
      ),
      data: (documents) {
        if (documents.isEmpty) {
          return EmptyStateView(
            icon: style.icon,
            title: 'No ${style.label.toLowerCase()}s yet',
            message: 'Import a ${style.label.toLowerCase()} to see it here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          itemCount: documents.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final document = documents[index];
            return DocumentListTile(
              document: document,
              onTap: () => context.push('${AppRoutes.document}?id=${document.id}'),
            );
          },
        );
      },
    );
  }
}
