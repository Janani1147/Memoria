import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/core/di/providers.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/entities/document_type.dart';

final recentlyIndexedProvider = FutureProvider.autoDispose<List<DocumentEntity>>((ref) async {
  final result = await ref.watch(getRecentlyIndexedUseCaseProvider)(limit: 12);
  return result.fold((docs) => docs, (failure) => throw failure);
});

final documentCountsByTypeProvider = FutureProvider.autoDispose<Map<DocumentType, int>>((ref) async {
  final repository = ref.watch(documentRepositoryProvider);
  final result = await repository.getCountsByType();
  return result.fold((counts) => counts, (failure) => throw failure);
});

final allDocumentsProvider =
    FutureProvider.autoDispose.family<List<DocumentEntity>, DocumentType?>((ref, filterType) async {
  final result = await ref.watch(getAllDocumentsUseCaseProvider)(filterType: filterType);
  return result.fold((docs) => docs, (failure) => throw failure);
});

final documentByIdProvider = FutureProvider.autoDispose.family<DocumentEntity?, String>((ref, id) async {
  final result = await ref.watch(getDocumentByIdUseCaseProvider)(id);
  return result.fold((doc) => doc, (failure) => throw failure);
});

/// Invalidates every provider that reads document data — called after any
/// import/delete/reindex so Home, Search, and Statistics all pick up the
/// change without each screen needing to know about the others.
///
/// `Ref` (used inside notifiers/providers) and `WidgetRef` (used inside
/// `ConsumerWidget.build`) are distinct, unrelated types in Riverpod, so
/// this is split into two entry points that do the same three invalidations
/// rather than one function typed to accept either.
void invalidateDocumentProviders(Ref ref) {
  ref.invalidate(recentlyIndexedProvider);
  ref.invalidate(documentCountsByTypeProvider);
  ref.invalidate(allDocumentsProvider);
}

void invalidateDocumentProvidersFromWidget(WidgetRef ref) {
  ref.invalidate(recentlyIndexedProvider);
  ref.invalidate(documentCountsByTypeProvider);
  ref.invalidate(allDocumentsProvider);
}

enum ImportStatus { idle, running, success, error }

class ImportState {
  const ImportState({this.status = ImportStatus.idle, this.currentFileName, this.importedCount = 0, this.failure});

  final ImportStatus status;
  final String? currentFileName;
  final int importedCount;
  final Failure? failure;

  ImportState copyWith({
    ImportStatus? status,
    String? currentFileName,
    int? importedCount,
    Failure? failure,
  }) {
    return ImportState(
      status: status ?? this.status,
      currentFileName: currentFileName ?? this.currentFileName,
      importedCount: importedCount ?? this.importedCount,
      failure: failure,
    );
  }
}

class ImportNotifier extends StateNotifier<ImportState> {
  ImportNotifier(this._ref) : super(const ImportState());

  final Ref _ref;

  Future<void> importFile(String path, DocumentType type) async {
    state = state.copyWith(status: ImportStatus.running, currentFileName: path);
    final result = await _ref.read(importDocumentUseCaseProvider)(path, type);
    result.fold(
      (_) {
        state = state.copyWith(status: ImportStatus.success, importedCount: 1);
        invalidateDocumentProviders(_ref);
      },
      (failure) => state = state.copyWith(status: ImportStatus.error, failure: failure),
    );
  }

  Future<void> importFolder(String folderPath) async {
    state = state.copyWith(status: ImportStatus.running, currentFileName: folderPath);
    final result = await _ref.read(importFolderUseCaseProvider)(folderPath);
    result.fold(
      (docs) {
        state = state.copyWith(status: ImportStatus.success, importedCount: docs.length);
        invalidateDocumentProviders(_ref);
      },
      (failure) => state = state.copyWith(status: ImportStatus.error, failure: failure),
    );
  }

  Future<void> createNote({required String title, required String content}) async {
    state = state.copyWith(status: ImportStatus.running, currentFileName: title);
    final result = await _ref.read(createNoteUseCaseProvider)(title: title, content: content);
    result.fold(
      (_) {
        state = state.copyWith(status: ImportStatus.success, importedCount: 1);
        invalidateDocumentProviders(_ref);
      },
      (failure) => state = state.copyWith(status: ImportStatus.error, failure: failure),
    );
  }

  void reset() => state = const ImportState();
}

final importNotifierProvider = StateNotifierProvider<ImportNotifier, ImportState>((ref) {
  return ImportNotifier(ref);
});
