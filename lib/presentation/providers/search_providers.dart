import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/core/di/providers.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/domain/entities/recent_search_entity.dart';
import 'package:memoria/domain/entities/search_result_entity.dart';

enum SearchStatus { idle, loading, success, error }

class SearchState {
  const SearchState({
    this.status = SearchStatus.idle,
    this.query = '',
    this.filterType,
    this.results = const [],
    this.failure,
  });

  final SearchStatus status;
  final String query;
  final DocumentType? filterType;
  final List<SearchResultEntity> results;
  final Failure? failure;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    DocumentType? filterType,
    bool clearFilter = false,
    List<SearchResultEntity>? results,
    Failure? failure,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      filterType: clearFilter ? null : (filterType ?? this.filterType),
      results: results ?? this.results,
      failure: failure,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier(this._ref) : super(const SearchState());

  final Ref _ref;

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = state.copyWith(query: query, status: SearchStatus.idle, results: []);
      return;
    }
    state = state.copyWith(query: query, status: SearchStatus.loading);
    final result = await _ref.read(searchDocumentsUseCaseProvider)(query, filterType: state.filterType);
    await result.fold(
      (results) async {
        state = state.copyWith(status: SearchStatus.success, results: results);
        await _ref.read(saveRecentSearchUseCaseProvider)(query, results.length);
        _ref.invalidate(recentSearchesProvider);
      },
      (failure) async => state = state.copyWith(status: SearchStatus.error, failure: failure),
    );
  }

  Future<void> setFilter(DocumentType? type) async {
    state = state.copyWith(filterType: type, clearFilter: type == null);
    if (state.query.isNotEmpty) {
      await search(state.query);
    }
  }

  void clear() => state = const SearchState();
}

final searchNotifierProvider = StateNotifierProvider.autoDispose<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref);
});

class RecentSearchesNotifier extends StateNotifier<List<RecentSearchEntity>> {
  RecentSearchesNotifier(this._ref) : super(const []) {
    refresh();
  }

  final Ref _ref;

  Future<void> refresh() async {
    final result = await _ref.read(getRecentSearchesUseCaseProvider)();
    result.fold((searches) => state = searches, (_) => null);
  }

  Future<void> delete(int id) async {
    await _ref.read(deleteRecentSearchUseCaseProvider)(id);
    await refresh();
  }

  Future<void> clear() async {
    await _ref.read(clearRecentSearchesUseCaseProvider)();
    await refresh();
  }
}

final recentSearchesProvider = StateNotifierProvider<RecentSearchesNotifier, List<RecentSearchEntity>>((ref) {
  return RecentSearchesNotifier(ref);
});

final searchSuggestionsProvider = FutureProvider.autoDispose.family<List<String>, String>((ref, partialQuery) async {
  if (partialQuery.trim().isEmpty) return const [];
  final result = await ref.watch(getSearchSuggestionsUseCaseProvider)(partialQuery);
  return result.fold((suggestions) => suggestions, (_) => const []);
});
