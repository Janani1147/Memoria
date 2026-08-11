import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/app_settings_entity.dart';
import 'package:memoria/domain/repositories/settings_repository.dart';

class GetSettingsUseCase {
  const GetSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<Result<AppSettingsEntity>> call() => _repository.getSettings();
}

class UpdateSettingsUseCase {
  const UpdateSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<Result<void>> call(AppSettingsEntity settings) => _repository.updateSettings(settings);
}
