import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/core/constants/app_constants.dart';
import 'package:memoria/core/navigation/app_router.dart';
import 'package:memoria/core/theme/app_theme.dart';
import 'package:memoria/domain/entities/app_settings_entity.dart';
import 'package:memoria/presentation/providers/settings_providers.dart';
import 'package:memoria/workmanager/background_indexing_task.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // WorkManager registration is best-effort: on a platform without the
  // native plugin registered (e.g. a test host) this should never crash
  // app startup.
  try {
    await BackgroundIndexingScheduler.initialize();
    await BackgroundIndexingScheduler.schedulePeriodic();
  } catch (_) {
    // Background indexing simply won't run this session; foreground
    // import/search still work fully.
  }

  runApp(const ProviderScope(child: MemoriaApp()));
}

class MemoriaApp extends ConsumerWidget {
  const MemoriaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: _toFlutterThemeMode(settings.themeMode),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    );
  }

  ThemeMode _toFlutterThemeMode(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };
  }
}
