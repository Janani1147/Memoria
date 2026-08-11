import 'package:flutter/widgets.dart';
import 'package:memoria/core/constants/app_constants.dart';
import 'package:memoria/data/datasources/local/app_database.dart';
import 'package:memoria/data/datasources/local/document_local_datasource.dart';
import 'package:memoria/data/datasources/local/embedding_local_datasource.dart';
import 'package:memoria/data/datasources/local/index_status_local_datasource.dart';
import 'package:memoria/data/datasources/local/settings_local_datasource.dart';
import 'package:memoria/data/repositories/document_repository_impl.dart';
import 'package:memoria/data/services/embedding_service.dart';
import 'package:memoria/data/services/indexing_service.dart';
import 'package:memoria/data/services/ocr_service.dart';
import 'package:memoria/data/services/pdf_service.dart';
import 'package:workmanager/workmanager.dart';

/// WorkManager runs this in a separate headless Flutter engine/isolate, so
/// it cannot reach the app's Riverpod [ProviderContainer] — it builds its
/// own minimal copy of the same dependency graph (same classes as
/// [core/di/providers.dart]) scoped to just what incremental indexing needs.
@pragma('vm:entry-point')
void backgroundIndexingCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();

    final ocrService = OcrService();
    final embeddingService = EmbeddingService();
    try {
      final database = AppDatabase.instance;
      final documentDataSource = DocumentLocalDataSource(database);
      final embeddingDataSource = EmbeddingLocalDataSource(database);
      final indexStatusDataSource = IndexStatusLocalDataSource(database);
      final settingsDataSource = SettingsLocalDataSource(database);
      final pdfService = PdfService(ocrService);
      final indexingService = IndexingService(
        ocrService: ocrService,
        pdfService: pdfService,
        embeddingService: embeddingService,
      );

      final repository = DocumentRepositoryImpl(
        documentDataSource: documentDataSource,
        embeddingDataSource: embeddingDataSource,
        indexStatusDataSource: indexStatusDataSource,
        settingsDataSource: settingsDataSource,
        indexingService: indexingService,
      );

      final result = await repository.runIncrementalIndex();
      return result.isOk;
    } catch (_) {
      return false;
    } finally {
      await ocrService.dispose();
      await embeddingService.dispose();
    }
  });
}

class BackgroundIndexingScheduler {
  BackgroundIndexingScheduler._();

  static Future<void> initialize() async {
    await Workmanager().initialize(backgroundIndexingCallbackDispatcher);
  }

  static Future<void> schedulePeriodic() async {
    await Workmanager().registerPeriodicTask(
      AppConstants.periodicIndexingTaskName,
      AppConstants.periodicIndexingTaskName,
      frequency: AppConstants.periodicIndexingInterval,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(requiresBatteryNotLow: true, networkType: NetworkType.notRequired),
    );
  }

  static Future<void> cancelPeriodic() async {
    await Workmanager().cancelByUniqueName(AppConstants.periodicIndexingTaskName);
  }

  /// Triggers one immediate background pass (e.g. right after the user
  /// grants storage permission for the first time), independent of the
  /// 6-hour periodic schedule.
  static Future<void> runOnce() async {
    await Workmanager().registerOneOffTask(
      '${AppConstants.oneOffIndexingTaskName}_${DateTime.now().millisecondsSinceEpoch}',
      AppConstants.oneOffIndexingTaskName,
      constraints: Constraints(requiresBatteryNotLow: true, networkType: NetworkType.notRequired),
    );
  }
}
