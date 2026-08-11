import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/presentation/screens/document/document_viewer_screen.dart';
import 'package:memoria/presentation/screens/home/home_screen.dart';
import 'package:memoria/presentation/screens/import/import_screen.dart';
import 'package:memoria/presentation/screens/notes/note_editor_screen.dart';
import 'package:memoria/presentation/screens/search/search_results_screen.dart';
import 'package:memoria/presentation/screens/settings/settings_screen.dart';
import 'package:memoria/presentation/screens/statistics/statistics_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String search = '/search';
  static const String document = '/document';
  static const String import = '/import';
  static const String settings = '/settings';
  static const String statistics = '/statistics';
  static const String noteEditor = '/note-editor';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) {
          final query = state.uri.queryParameters['q'] ?? '';
          final typeParam = state.uri.queryParameters['type'];
          final filterType = (typeParam == null || typeParam.isEmpty)
              ? null
              : DocumentType.fromStorageValue(typeParam);
          return SearchResultsScreen(initialQuery: query, initialFilterType: filterType);
        },
      ),
      GoRoute(
        path: AppRoutes.document,
        builder: (context, state) {
          final documentId = state.uri.queryParameters['id'] ?? '';
          return DocumentViewerScreen(documentId: documentId);
        },
      ),
      GoRoute(
        path: AppRoutes.import,
        builder: (context, state) => const ImportScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.statistics,
        builder: (context, state) => const StatisticsScreen(),
      ),
      GoRoute(
        path: AppRoutes.noteEditor,
        builder: (context, state) {
          final documentId = state.uri.queryParameters['id'];
          return NoteEditorScreen(documentId: documentId);
        },
      ),
    ],
  );
});
