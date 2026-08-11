import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/app_settings_entity.dart';

abstract interface class SettingsRepository {
  Future<Result<AppSettingsEntity>> getSettings();

  Future<Result<void>> updateSettings(AppSettingsEntity settings);
}
