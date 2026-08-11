import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/utils/result.dart';
import 'package:memoria/data/constants/settings_keys.dart';
import 'package:memoria/data/datasources/local/settings_local_datasource.dart';
import 'package:memoria/domain/entities/app_settings_entity.dart';
import 'package:memoria/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._dataSource);

  final SettingsLocalDataSource _dataSource;

  @override
  Future<Result<AppSettingsEntity>> getSettings() async {
    try {
      final map = await _dataSource.getAll();
      final settings = AppSettingsEntity(
        themeMode: AppThemeMode.values.firstWhere(
          (m) => m.name == map[SettingsKeys.themeMode],
          orElse: () => AppThemeMode.system,
        ),
        backgroundIndexingEnabled: map[SettingsKeys.backgroundIndexingEnabled] != 'false',
        indexOnWifiOnly: map[SettingsKeys.indexOnWifiOnly] == 'true',
        minSimilarityPercent: int.tryParse(map[SettingsKeys.minSimilarityPercent] ?? '') ?? 15,
      );
      return Result.ok(settings);
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }

  @override
  Future<Result<void>> updateSettings(AppSettingsEntity settings) async {
    try {
      await _dataSource.setValues({
        SettingsKeys.themeMode: settings.themeMode.name,
        SettingsKeys.backgroundIndexingEnabled: settings.backgroundIndexingEnabled.toString(),
        SettingsKeys.indexOnWifiOnly: settings.indexOnWifiOnly.toString(),
        SettingsKeys.minSimilarityPercent: settings.minSimilarityPercent.toString(),
      });
      return const Result.ok(null);
    } catch (_) {
      return const Result.err(DatabaseFailure());
    }
  }
}
